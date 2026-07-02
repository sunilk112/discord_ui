import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/message_entity.dart';
import '../../domain/entities/reaction_entity.dart';
import '../../domain/usecases/send_message.dart';
import '../../domain/usecases/toggle_reaction.dart';
import 'chat_providers.dart';

/// Loads and manages the message log for a single conversation, with
/// optimistic sending: the message appears immediately as `pending`, then is
/// reconciled once the (mock) backend confirms it.
///
/// The conversation id is injected via the constructor by the family provider.
class MessagesController extends AsyncNotifier<List<MessageEntity>> {
  MessagesController(this.conversationId);

  final String conversationId;

  @override
  Future<List<MessageEntity>> build() async {
    final result =
        await ref.read(getMessagesProvider).call(conversationId);
    return result.when(
      success: (data) => data,
      failure: (f) => throw Exception(f.message),
    );
  }

  Future<void> send(String content) async {
    final text = content.trim();
    if (text.isEmpty) return;

    final current = state.value ?? const <MessageEntity>[];

    // Optimistic message — distinguishable by its temporary id + pending flag.
    final optimistic = MessageEntity(
      id: 'tmp-${current.length}-${text.hashCode}',
      conversationId: conversationId,
      authorId: 'me',
      authorName: 'You',
      content: text,
      sentAt: DateTime.now(),
      isMine: true,
      pending: true,
    );
    state = AsyncData([...current, optimistic]);

    final result = await ref.read(sendMessageProvider).call(
          SendMessageParams(conversationId: conversationId, content: text),
        );

    result.when(
      success: (saved) {
        final list = [...(state.value ?? const <MessageEntity>[])];
        final idx = list.indexWhere((m) => m.id == optimistic.id);
        if (idx != -1) {
          list[idx] = saved;
        } else {
          list.add(saved);
        }
        state = AsyncData(list);
      },
      failure: (_) {
        // Roll back the optimistic message on failure.
        final list = [...(state.value ?? const <MessageEntity>[])]
          ..removeWhere((m) => m.id == optimistic.id);
        state = AsyncData(list);
      },
    );
  }

  /// Optimistically toggles [emoji] on [messageId], then reconciles with the
  /// data source (rolling back on failure).
  Future<void> toggleReaction(String messageId, String emoji) async {
    final before = state.value ?? const <MessageEntity>[];
    final idx = before.indexWhere((m) => m.id == messageId);
    if (idx == -1) return;

    state = AsyncData(_applyLocalToggle(before, idx, emoji));

    final result = await ref.read(toggleReactionProvider).call(
          ToggleReactionParams(
            conversationId: conversationId,
            messageId: messageId,
            emoji: emoji,
          ),
        );

    result.when(
      success: (updated) {
        final list = [...(state.value ?? const <MessageEntity>[])];
        final i = list.indexWhere((m) => m.id == messageId);
        if (i != -1) list[i] = updated;
        state = AsyncData(list);
      },
      failure: (_) => state = AsyncData(before), // revert
    );
  }

  /// Pure local toggle used for the optimistic update.
  List<MessageEntity> _applyLocalToggle(
      List<MessageEntity> messages, int idx, String emoji) {
    final message = messages[idx];
    final reactions = [...message.reactions];
    final rIdx = reactions.indexWhere((r) => r.emoji == emoji);

    if (rIdx == -1) {
      reactions.add(ReactionEntity(emoji: emoji, count: 1, reactedByMe: true));
    } else {
      final r = reactions[rIdx];
      if (r.reactedByMe) {
        if (r.count <= 1) {
          reactions.removeAt(rIdx);
        } else {
          reactions[rIdx] = r.copyWith(count: r.count - 1, reactedByMe: false);
        }
      } else {
        reactions[rIdx] = r.copyWith(count: r.count + 1, reactedByMe: true);
      }
    }

    final list = [...messages];
    list[idx] = message.copyWith(reactions: reactions);
    return list;
  }
}

final messagesControllerProvider = AsyncNotifierProvider.family<
    MessagesController, List<MessageEntity>, String>(MessagesController.new);

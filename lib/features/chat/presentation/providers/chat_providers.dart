import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/usecase/usecase.dart';
import '../../data/datasources/chat_mock_data_source.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/usecases/get_conversations.dart';
import '../../domain/usecases/get_messages.dart';
import '../../domain/usecases/send_message.dart';
import '../../domain/usecases/toggle_reaction.dart';

// --- Dependency injection (data -> repository -> use cases) ---

final chatDataSourceProvider = Provider<ChatMockDataSource>(
  (ref) => ChatMockDataSourceImpl(),
);

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepositoryImpl(ref.watch(chatDataSourceProvider)),
);

final getConversationsProvider = Provider<GetConversations>(
  (ref) => GetConversations(ref.watch(chatRepositoryProvider)),
);

final getMessagesProvider = Provider<GetMessages>(
  (ref) => GetMessages(ref.watch(chatRepositoryProvider)),
);

final sendMessageProvider = Provider<SendMessage>(
  (ref) => SendMessage(ref.watch(chatRepositoryProvider)),
);

final toggleReactionProvider = Provider<ToggleReaction>(
  (ref) => ToggleReaction(ref.watch(chatRepositoryProvider)),
);

// --- UI state ---

/// DM list shown on the home screen.
final conversationsProvider =
    FutureProvider<List<ConversationEntity>>((ref) async {
  final result =
      await ref.watch(getConversationsProvider).call(const NoParams());
  return result.when(
    success: (data) => data,
    failure: (f) => throw Exception(f.message),
  );
});

/// Resolves a single conversation by id (used in the chat app bar).
final conversationByIdProvider =
    Provider.family<AsyncValue<ConversationEntity?>, String>((ref, id) {
  return ref.watch(conversationsProvider).whenData(
        (list) => list.where((c) => c.id == id).firstOrNull,
      );
});

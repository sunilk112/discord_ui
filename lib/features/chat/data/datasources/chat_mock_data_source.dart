import '../../../../core/domain/presence_status.dart';
import '../../domain/entities/reaction_entity.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

/// In-memory chat backend. Holds conversations and a per-conversation message
/// log, and supports appending newly sent messages so the UI feels live.
abstract class ChatMockDataSource {
  Future<List<ConversationModel>> conversations();
  Future<List<MessageModel>> messages(String conversationId);
  Future<MessageModel> append(String conversationId, String content);
  Future<MessageModel> toggleReaction(
    String conversationId,
    String messageId,
    String emoji,
  );
}

class ChatMockDataSourceImpl implements ChatMockDataSource {
  ChatMockDataSourceImpl() {
    _seed();
  }

  final _store = <String, List<MessageModel>>{};
  int _counter = 0;

  late final List<ConversationModel> _conversations;

  void _seed() {
    final now = DateTime.now();
    _conversations = [
      ConversationModel(
        id: 'dm1',
        name: 'Sarah Chen',
        lastMessage: 'See you at the standup! 👋',
        lastMessageAt: now.subtract(const Duration(minutes: 4)),
        status: PresenceStatus.online,
        unreadCount: 2,
      ),
      ConversationModel(
        id: 'dm2',
        name: 'Design Team',
        lastMessage: 'Alex: pushed the new mockups',
        lastMessageAt: now.subtract(const Duration(minutes: 38)),
        status: PresenceStatus.idle,
        isGroup: true,
        unreadCount: 5,
      ),
      ConversationModel(
        id: 'dm3',
        name: 'Marcus Lee',
        lastMessage: 'Sounds good, ship it 🚀',
        lastMessageAt: now.subtract(const Duration(hours: 2)),
        status: PresenceStatus.dnd,
      ),
      ConversationModel(
        id: 'dm4',
        name: 'Priya Patel',
        lastMessage: 'Thanks for the review!',
        lastMessageAt: now.subtract(const Duration(hours: 5)),
        status: PresenceStatus.online,
      ),
      ConversationModel(
        id: 'dm5',
        name: 'Game Night',
        lastMessage: 'Tom: who is up for tonight?',
        lastMessageAt: now.subtract(const Duration(days: 1)),
        status: PresenceStatus.offline,
        isGroup: true,
      ),
    ];

    _store['dm1'] = [
      _msg('dm1', 'u_sarah', 'Sarah Chen',
          'Hey! Did you get a chance to look at the PR?',
          now.subtract(const Duration(minutes: 22))),
      _msg('dm1', 'me', 'You', 'Yes! Reviewing it now, looks solid 💪',
          now.subtract(const Duration(minutes: 18)), mine: true),
      _msg('dm1', 'u_sarah', 'Sarah Chen',
          'Awesome. I refactored the auth flow like we discussed.',
          now.subtract(const Duration(minutes: 16))),
      _msg('dm1', 'me', 'You', 'Clean architecture all the way 🙌',
          now.subtract(const Duration(minutes: 14)), mine: true, reactions: const [
        ReactionEntity(emoji: '🔥', count: 2, reactedByMe: false),
        ReactionEntity(emoji: '🙌', count: 1, reactedByMe: true),
      ]),
      _msg('dm1', 'u_sarah', 'Sarah Chen', 'See you at the standup! 👋',
          now.subtract(const Duration(minutes: 4))),
    ];
    _store['dm2'] = [
      _msg('dm2', 'u_alex', 'Alex Rivera', 'pushed the new mockups',
          now.subtract(const Duration(minutes: 38))),
      _msg('dm2', 'u_jo', 'Jordan', 'These look 🔥',
          now.subtract(const Duration(minutes: 30))),
    ];
    _store['dm3'] = [
      _msg('dm3', 'u_marcus', 'Marcus Lee', 'Sounds good, ship it 🚀',
          now.subtract(const Duration(hours: 2))),
    ];
    _store['dm4'] = [
      _msg('dm4', 'u_priya', 'Priya Patel', 'Thanks for the review!',
          now.subtract(const Duration(hours: 5))),
    ];
    _store['dm5'] = [
      _msg('dm5', 'u_tom', 'Tom', 'who is up for tonight?',
          now.subtract(const Duration(days: 1))),
    ];
  }

  MessageModel _msg(String conv, String authorId, String author, String content,
      DateTime at,
      {bool mine = false, List<ReactionEntity> reactions = const []}) {
    return MessageModel(
      id: 'm${_counter++}',
      conversationId: conv,
      authorId: authorId,
      authorName: author,
      content: content,
      sentAt: at,
      isMine: mine,
      reactions: reactions,
    );
  }

  @override
  Future<List<ConversationModel>> conversations() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return _conversations;
  }

  @override
  Future<List<MessageModel>> messages(String conversationId) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_store[conversationId] ?? const []);
  }

  @override
  Future<MessageModel> append(String conversationId, String content) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final message = _msg(
      conversationId,
      'me',
      'You',
      content,
      DateTime.now(),
      mine: true,
    );
    _store.putIfAbsent(conversationId, () => []).add(message);
    return message;
  }

  @override
  Future<MessageModel> toggleReaction(
    String conversationId,
    String messageId,
    String emoji,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final list = _store[conversationId];
    if (list == null) throw StateError('Unknown conversation');
    final idx = list.indexWhere((m) => m.id == messageId);
    if (idx == -1) throw StateError('Unknown message');

    final message = list[idx];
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

    final updated = message.withReactions(reactions);
    list[idx] = updated;
    return updated;
  }
}

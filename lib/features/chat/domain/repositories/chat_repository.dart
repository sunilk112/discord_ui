import '../../../../core/utils/result.dart';
import '../entities/conversation_entity.dart';
import '../entities/message_entity.dart';

abstract class ChatRepository {
  Future<Result<List<ConversationEntity>>> getConversations();

  Future<Result<List<MessageEntity>>> getMessages(String conversationId);

  /// Persists [content] to [conversationId] and returns the stored message.
  Future<Result<MessageEntity>> sendMessage({
    required String conversationId,
    required String content,
  });

  /// Toggles the current user's [emoji] reaction on a message and returns the
  /// updated message.
  Future<Result<MessageEntity>> toggleReaction({
    required String conversationId,
    required String messageId,
    required String emoji,
  });
}

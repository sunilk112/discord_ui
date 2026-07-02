import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_mock_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._dataSource);

  final ChatMockDataSource _dataSource;

  @override
  Future<Result<List<ConversationEntity>>> getConversations() async {
    try {
      return Success(await _dataSource.conversations());
    } catch (_) {
      return const Error(ServerFailure());
    }
  }

  @override
  Future<Result<List<MessageEntity>>> getMessages(
      String conversationId) async {
    try {
      return Success(await _dataSource.messages(conversationId));
    } catch (_) {
      return const Error(ServerFailure());
    }
  }

  @override
  Future<Result<MessageEntity>> sendMessage({
    required String conversationId,
    required String content,
  }) async {
    try {
      final trimmed = content.trim();
      if (trimmed.isEmpty) {
        return const Error(ValidationFailure('Message cannot be empty.'));
      }
      return Success(await _dataSource.append(conversationId, trimmed));
    } catch (_) {
      return const Error(ServerFailure('Could not send your message.'));
    }
  }

  @override
  Future<Result<MessageEntity>> toggleReaction({
    required String conversationId,
    required String messageId,
    required String emoji,
  }) async {
    try {
      return Success(
        await _dataSource.toggleReaction(conversationId, messageId, emoji),
      );
    } catch (_) {
      return const Error(ServerFailure('Could not update reaction.'));
    }
  }
}

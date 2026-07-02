import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/message_entity.dart';
import '../repositories/chat_repository.dart';

class GetMessages implements UseCase<List<MessageEntity>, String> {
  const GetMessages(this._repository);

  final ChatRepository _repository;

  @override
  Future<Result<List<MessageEntity>>> call(String conversationId) =>
      _repository.getMessages(conversationId);
}

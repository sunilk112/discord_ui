import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/conversation_entity.dart';
import '../repositories/chat_repository.dart';

class GetConversations implements UseCase<List<ConversationEntity>, NoParams> {
  const GetConversations(this._repository);

  final ChatRepository _repository;

  @override
  Future<Result<List<ConversationEntity>>> call(NoParams params) =>
      _repository.getConversations();
}

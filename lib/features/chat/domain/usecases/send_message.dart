import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/message_entity.dart';
import '../repositories/chat_repository.dart';

class SendMessage implements UseCase<MessageEntity, SendMessageParams> {
  const SendMessage(this._repository);

  final ChatRepository _repository;

  @override
  Future<Result<MessageEntity>> call(SendMessageParams params) {
    return _repository.sendMessage(
      conversationId: params.conversationId,
      content: params.content,
    );
  }
}

class SendMessageParams extends Equatable {
  const SendMessageParams({
    required this.conversationId,
    required this.content,
  });

  final String conversationId;
  final String content;

  @override
  List<Object?> get props => [conversationId, content];
}

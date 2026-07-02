import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/message_entity.dart';
import '../repositories/chat_repository.dart';

class ToggleReaction implements UseCase<MessageEntity, ToggleReactionParams> {
  const ToggleReaction(this._repository);

  final ChatRepository _repository;

  @override
  Future<Result<MessageEntity>> call(ToggleReactionParams params) {
    return _repository.toggleReaction(
      conversationId: params.conversationId,
      messageId: params.messageId,
      emoji: params.emoji,
    );
  }
}

class ToggleReactionParams extends Equatable {
  const ToggleReactionParams({
    required this.conversationId,
    required this.messageId,
    required this.emoji,
  });

  final String conversationId;
  final String messageId;
  final String emoji;

  @override
  List<Object?> get props => [conversationId, messageId, emoji];
}

import 'package:equatable/equatable.dart';

import 'reaction_entity.dart';

/// A single chat message within a conversation.
class MessageEntity extends Equatable {
  const MessageEntity({
    required this.id,
    required this.conversationId,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.sentAt,
    this.isMine = false,
    this.pending = false,
    this.reactions = const [],
  });

  final String id;
  final String conversationId;
  final String authorId;
  final String authorName;
  final String content;
  final DateTime sentAt;
  final bool isMine;

  /// True while an optimistic message is still being "sent".
  final bool pending;

  /// Aggregated emoji reactions on this message.
  final List<ReactionEntity> reactions;

  MessageEntity copyWith({
    bool? pending,
    List<ReactionEntity>? reactions,
  }) =>
      MessageEntity(
        id: id,
        conversationId: conversationId,
        authorId: authorId,
        authorName: authorName,
        content: content,
        sentAt: sentAt,
        isMine: isMine,
        pending: pending ?? this.pending,
        reactions: reactions ?? this.reactions,
      );

  @override
  List<Object?> get props => [
        id,
        conversationId,
        authorId,
        content,
        sentAt,
        isMine,
        pending,
        reactions,
      ];
}

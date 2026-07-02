import '../../domain/entities/message_entity.dart';
import '../../domain/entities/reaction_entity.dart';

class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.conversationId,
    required super.authorId,
    required super.authorName,
    required super.content,
    required super.sentAt,
    super.isMine,
    super.pending,
    super.reactions,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      conversationId: json['conversationId'] as String,
      authorId: json['authorId'] as String,
      authorName: json['authorName'] as String,
      content: json['content'] as String,
      sentAt: DateTime.parse(json['sentAt'] as String),
      isMine: json['isMine'] as bool? ?? false,
      reactions: (json['reactions'] as List<dynamic>?)
              ?.map((e) => ReactionEntity(
                    emoji: e['emoji'] as String,
                    count: e['count'] as int,
                    reactedByMe: e['reactedByMe'] as bool? ?? false,
                  ))
              .toList() ??
          const [],
    );
  }

  /// Returns a copy with replaced [reactions] (used by the mock data source).
  MessageModel withReactions(List<ReactionEntity> reactions) => MessageModel(
        id: id,
        conversationId: conversationId,
        authorId: authorId,
        authorName: authorName,
        content: content,
        sentAt: sentAt,
        isMine: isMine,
        pending: pending,
        reactions: reactions,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'conversationId': conversationId,
        'authorId': authorId,
        'authorName': authorName,
        'content': content,
        'sentAt': sentAt.toIso8601String(),
        'isMine': isMine,
        'reactions': reactions
            .map((r) => {
                  'emoji': r.emoji,
                  'count': r.count,
                  'reactedByMe': r.reactedByMe,
                })
            .toList(),
      };
}

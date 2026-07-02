import '../../../../core/domain/presence_status.dart';
import '../../domain/entities/conversation_entity.dart';

class ConversationModel extends ConversationEntity {
  const ConversationModel({
    required super.id,
    required super.name,
    required super.lastMessage,
    required super.lastMessageAt,
    super.status,
    super.unreadCount,
    super.isGroup,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) =>
      ConversationModel(
        id: json['id'] as String,
        name: json['name'] as String,
        lastMessage: json['lastMessage'] as String,
        lastMessageAt: DateTime.parse(json['lastMessageAt'] as String),
        status: PresenceStatus.values.byName(json['status'] as String? ?? 'offline'),
        unreadCount: json['unreadCount'] as int? ?? 0,
        isGroup: json['isGroup'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'lastMessage': lastMessage,
        'lastMessageAt': lastMessageAt.toIso8601String(),
        'status': status.name,
        'unreadCount': unreadCount,
        'isGroup': isGroup,
      };
}

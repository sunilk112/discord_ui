import 'package:equatable/equatable.dart';

import '../../../../core/domain/presence_status.dart';

/// A direct-message conversation shown in the home DM list.
class ConversationEntity extends Equatable {
  const ConversationEntity({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.lastMessageAt,
    this.status = PresenceStatus.offline,
    this.unreadCount = 0,
    this.isGroup = false,
  });

  final String id;
  final String name;
  final String lastMessage;
  final DateTime lastMessageAt;
  final PresenceStatus status;
  final int unreadCount;
  final bool isGroup;

  @override
  List<Object?> get props =>
      [id, name, lastMessage, lastMessageAt, status, unreadCount, isGroup];
}

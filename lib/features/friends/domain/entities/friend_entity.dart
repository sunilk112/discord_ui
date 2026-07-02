import 'package:equatable/equatable.dart';

import '../../../../core/domain/presence_status.dart';

/// Relationship state between the current user and another user.
enum FriendRelation { friend, incomingRequest, outgoingRequest, blocked }

/// A user in the current user's social graph.
class FriendEntity extends Equatable {
  const FriendEntity({
    required this.id,
    required this.name,
    required this.status,
    required this.relation,
    this.activity,
    this.mutualServers = 0,
  });

  final String id;
  final String name;
  final PresenceStatus status;
  final FriendRelation relation;

  /// Rich-presence line, e.g. "Playing Valorant" — null when none.
  final String? activity;
  final int mutualServers;

  bool get isOnline => status != PresenceStatus.offline;

  /// Secondary line shown under the name in the list.
  String get subtitle {
    if (activity != null) return activity!;
    return switch (relation) {
      FriendRelation.incomingRequest => 'Incoming friend request',
      FriendRelation.outgoingRequest => 'Outgoing friend request',
      FriendRelation.blocked => 'Blocked',
      FriendRelation.friend => switch (status) {
          PresenceStatus.online => 'Online',
          PresenceStatus.idle => 'Idle',
          PresenceStatus.dnd => 'Do Not Disturb',
          PresenceStatus.offline => 'Offline',
        },
    };
  }

  @override
  List<Object?> get props =>
      [id, name, status, relation, activity, mutualServers];
}

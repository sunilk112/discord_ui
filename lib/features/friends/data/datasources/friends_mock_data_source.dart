import '../../../../core/domain/presence_status.dart';
import '../../domain/entities/friend_entity.dart';
import '../models/friend_model.dart';

/// In-memory friends backend. Returns data-layer [FriendModel]s; mutations
/// return the updated list so the repository stays stateless.
abstract class FriendsMockDataSource {
  Future<List<FriendModel>> friends();
  Future<List<FriendModel>> accept(String id);
  Future<List<FriendModel>> remove(String id);
}

class FriendsMockDataSourceImpl implements FriendsMockDataSource {
  final _friends = <FriendModel>[
    const FriendModel(
      id: 'f1',
      name: 'Sarah Chen',
      status: PresenceStatus.online,
      relation: FriendRelation.friend,
      activity: 'Playing Valorant',
      mutualServers: 3,
    ),
    const FriendModel(
      id: 'f2',
      name: 'Marcus Lee',
      status: PresenceStatus.dnd,
      relation: FriendRelation.friend,
      activity: 'In a meeting',
      mutualServers: 1,
    ),
    const FriendModel(
      id: 'f3',
      name: 'Priya Patel',
      status: PresenceStatus.online,
      relation: FriendRelation.friend,
      mutualServers: 5,
    ),
    const FriendModel(
      id: 'f4',
      name: 'Jordan Blake',
      status: PresenceStatus.idle,
      relation: FriendRelation.friend,
      activity: 'Listening to Spotify',
      mutualServers: 2,
    ),
    const FriendModel(
      id: 'f5',
      name: 'Diego Morales',
      status: PresenceStatus.offline,
      relation: FriendRelation.friend,
      mutualServers: 0,
    ),
    const FriendModel(
      id: 'f6',
      name: 'Aiko Tanaka',
      status: PresenceStatus.online,
      relation: FriendRelation.incomingRequest,
      mutualServers: 4,
    ),
    const FriendModel(
      id: 'f7',
      name: 'Tom Wright',
      status: PresenceStatus.offline,
      relation: FriendRelation.outgoingRequest,
      mutualServers: 1,
    ),
  ];

  @override
  Future<List<FriendModel>> friends() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_friends);
  }

  @override
  Future<List<FriendModel>> accept(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final idx = _friends.indexWhere((f) => f.id == id);
    if (idx != -1) {
      _friends[idx] = _friends[idx].copyWith(relation: FriendRelation.friend);
    }
    return List.unmodifiable(_friends);
  }

  @override
  Future<List<FriendModel>> remove(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _friends.removeWhere((f) => f.id == id);
    return List.unmodifiable(_friends);
  }
}

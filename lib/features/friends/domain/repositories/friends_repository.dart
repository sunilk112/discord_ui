import '../../../../core/utils/result.dart';
import '../entities/friend_entity.dart';

abstract class FriendsRepository {
  Future<Result<List<FriendEntity>>> getFriends();

  /// Accept an incoming request — promotes it to a [FriendRelation.friend].
  Future<Result<List<FriendEntity>>> acceptRequest(String friendId);

  /// Decline an incoming / cancel an outgoing request, or remove a friend.
  Future<Result<List<FriendEntity>>> removeRelation(String friendId);
}

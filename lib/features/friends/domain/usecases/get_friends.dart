import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/friend_entity.dart';
import '../repositories/friends_repository.dart';

class GetFriends implements UseCase<List<FriendEntity>, NoParams> {
  const GetFriends(this._repository);

  final FriendsRepository _repository;

  @override
  Future<Result<List<FriendEntity>>> call(NoParams params) =>
      _repository.getFriends();
}

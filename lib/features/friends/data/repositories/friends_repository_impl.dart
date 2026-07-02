import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/friend_entity.dart';
import '../../domain/repositories/friends_repository.dart';
import '../datasources/friends_mock_data_source.dart';

class FriendsRepositoryImpl implements FriendsRepository {
  FriendsRepositoryImpl(this._dataSource);

  final FriendsMockDataSource _dataSource;

  @override
  Future<Result<List<FriendEntity>>> getFriends() async {
    try {
      return Success(await _dataSource.friends());
    } catch (_) {
      return const Error(ServerFailure());
    }
  }

  @override
  Future<Result<List<FriendEntity>>> acceptRequest(String friendId) async {
    try {
      return Success(await _dataSource.accept(friendId));
    } catch (_) {
      return const Error(ServerFailure('Could not accept request.'));
    }
  }

  @override
  Future<Result<List<FriendEntity>>> removeRelation(String friendId) async {
    try {
      return Success(await _dataSource.remove(friendId));
    } catch (_) {
      return const Error(ServerFailure('Could not update friend.'));
    }
  }
}

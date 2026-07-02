import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/community_entity.dart';
import '../../domain/repositories/community_repository.dart';
import '../datasources/community_mock_data_source.dart';

class CommunityRepositoryImpl implements CommunityRepository {
  CommunityRepositoryImpl(this._dataSource);

  final CommunityMockDataSource _dataSource;

  @override
  Future<Result<List<CommunityEntity>>> getJoinedCommunities() async {
    try {
      return Success(await _dataSource.joinedCommunities());
    } catch (_) {
      return const Error(ServerFailure());
    }
  }

  @override
  Future<Result<List<CommunityEntity>>> getDiscoverCommunities() async {
    try {
      return Success(await _dataSource.discoverCommunities());
    } catch (_) {
      return const Error(ServerFailure());
    }
  }
}

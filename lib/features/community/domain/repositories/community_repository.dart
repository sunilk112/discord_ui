import '../../../../core/utils/result.dart';
import '../entities/community_entity.dart';

abstract class CommunityRepository {
  /// Communities the user has already joined (server rail).
  Future<Result<List<CommunityEntity>>> getJoinedCommunities();

  /// Communities available to discover and join.
  Future<Result<List<CommunityEntity>>> getDiscoverCommunities();
}

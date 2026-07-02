import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/community_entity.dart';
import '../repositories/community_repository.dart';

class GetDiscoverCommunities
    implements UseCase<List<CommunityEntity>, NoParams> {
  const GetDiscoverCommunities(this._repository);

  final CommunityRepository _repository;

  @override
  Future<Result<List<CommunityEntity>>> call(NoParams params) =>
      _repository.getDiscoverCommunities();
}

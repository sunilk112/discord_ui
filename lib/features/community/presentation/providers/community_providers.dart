import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/usecase/usecase.dart';
import '../../data/datasources/community_mock_data_source.dart';
import '../../data/repositories/community_repository_impl.dart';
import '../../domain/entities/community_entity.dart';
import '../../domain/repositories/community_repository.dart';
import '../../domain/usecases/get_discover_communities.dart';
import '../../domain/usecases/get_joined_communities.dart';

final communityDataSourceProvider = Provider<CommunityMockDataSource>(
  (ref) => CommunityMockDataSourceImpl(),
);

final communityRepositoryProvider = Provider<CommunityRepository>(
  (ref) => CommunityRepositoryImpl(ref.watch(communityDataSourceProvider)),
);

final getJoinedCommunitiesProvider = Provider<GetJoinedCommunities>(
  (ref) => GetJoinedCommunities(ref.watch(communityRepositoryProvider)),
);

final getDiscoverCommunitiesProvider = Provider<GetDiscoverCommunities>(
  (ref) => GetDiscoverCommunities(ref.watch(communityRepositoryProvider)),
);

/// Communities shown in the server rail / home.
final joinedCommunitiesProvider =
    FutureProvider<List<CommunityEntity>>((ref) async {
  final result =
      await ref.watch(getJoinedCommunitiesProvider).call(const NoParams());
  return result.when(
    success: (data) => data,
    failure: (f) => throw Exception(f.message),
  );
});

/// Communities shown in discovery.
final discoverCommunitiesProvider =
    FutureProvider<List<CommunityEntity>>((ref) async {
  final result =
      await ref.watch(getDiscoverCommunitiesProvider).call(const NoParams());
  return result.when(
    success: (data) => data,
    failure: (f) => throw Exception(f.message),
  );
});

/// Currently selected community id in the server rail (null = Direct Messages).
class SelectedCommunity extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedCommunityIdProvider =
    NotifierProvider<SelectedCommunity, String?>(SelectedCommunity.new);

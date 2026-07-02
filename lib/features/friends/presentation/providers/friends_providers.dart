import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/usecase/usecase.dart';
import '../../data/datasources/friends_mock_data_source.dart';
import '../../data/repositories/friends_repository_impl.dart';
import '../../domain/entities/friend_entity.dart';
import '../../domain/repositories/friends_repository.dart';
import '../../domain/usecases/get_friends.dart';
import '../../domain/usecases/respond_to_request.dart';

// --- DI graph ---

final friendsDataSourceProvider = Provider<FriendsMockDataSource>(
  (ref) => FriendsMockDataSourceImpl(),
);

final friendsRepositoryProvider = Provider<FriendsRepository>(
  (ref) => FriendsRepositoryImpl(ref.watch(friendsDataSourceProvider)),
);

final getFriendsProvider = Provider<GetFriends>(
  (ref) => GetFriends(ref.watch(friendsRepositoryProvider)),
);

final respondToRequestProvider = Provider<RespondToRequest>(
  (ref) => RespondToRequest(ref.watch(friendsRepositoryProvider)),
);

// --- State ---

/// Loads and manages the friends list, with request accept/decline actions.
class FriendsController extends AsyncNotifier<List<FriendEntity>> {
  @override
  Future<List<FriendEntity>> build() async {
    final result = await ref.read(getFriendsProvider).call(const NoParams());
    return result.when(
      success: (data) => data,
      failure: (f) => throw Exception(f.message),
    );
  }

  Future<void> accept(String friendId) =>
      _respond(friendId, accept: true);

  Future<void> remove(String friendId) =>
      _respond(friendId, accept: false);

  Future<void> _respond(String friendId, {required bool accept}) async {
    final result = await ref.read(respondToRequestProvider).call(
          RespondParams(friendId: friendId, accept: accept),
        );
    result.when(
      success: (updated) => state = AsyncData(updated),
      failure: (_) {}, // keep current state on failure
    );
  }
}

final friendsControllerProvider =
    AsyncNotifierProvider<FriendsController, List<FriendEntity>>(
        FriendsController.new);

/// Convenience: friend counts per relation, for tab badges / headers.
final pendingRequestCountProvider = Provider<int>((ref) {
  final friends = ref.watch(friendsControllerProvider).asData?.value ?? [];
  return friends
      .where((f) => f.relation == FriendRelation.incomingRequest)
      .length;
});

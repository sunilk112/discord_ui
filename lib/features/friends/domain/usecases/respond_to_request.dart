import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/friend_entity.dart';
import '../repositories/friends_repository.dart';

/// Accept or remove a relationship. Returns the updated friends list so the
/// presentation layer can refresh in one round trip.
class RespondToRequest
    implements UseCase<List<FriendEntity>, RespondParams> {
  const RespondToRequest(this._repository);

  final FriendsRepository _repository;

  @override
  Future<Result<List<FriendEntity>>> call(RespondParams params) {
    return params.accept
        ? _repository.acceptRequest(params.friendId)
        : _repository.removeRelation(params.friendId);
  }
}

class RespondParams extends Equatable {
  const RespondParams({required this.friendId, required this.accept});

  final String friendId;
  final bool accept;

  @override
  List<Object?> get props => [friendId, accept];
}

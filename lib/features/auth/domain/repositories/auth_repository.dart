import '../../../../core/utils/result.dart';
import '../entities/user_entity.dart';

/// Abstract auth contract owned by the domain layer. The data layer provides a
/// concrete implementation; the presentation layer depends only on this.
abstract class AuthRepository {
  Future<Result<UserEntity>> signIn({
    required String email,
    required String password,
  });

  Future<Result<UserEntity>> signUp({
    required String username,
    required String email,
    required String password,
  });

  Future<Result<void>> signOut();

  /// Returns the cached user if a session exists, otherwise `null` data.
  Future<Result<UserEntity?>> currentUser();
}

import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../models/user_model.dart';

/// Concrete [AuthRepository]. Auth is simulated locally (no backend): any valid
/// email/password is accepted and the session is cached. The boundary is kept
/// clean so this can be replaced by a remote-backed implementation later.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._local);

  final AuthLocalDataSource _local;

  String _idFrom(String seed) =>
      seed.hashCode.toUnsigned(32).toRadixString(10).padLeft(6, '0');

  String _tagFrom(String seed) =>
      (1000 + seed.hashCode.abs() % 9000).toString();

  @override
  Future<Result<UserEntity>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (password.length < 6) {
        return const Error(AuthFailure('Invalid email or password.'));
      }
      final username = email.split('@').first;
      final user = UserModel(
        id: _idFrom(email),
        username: username.isEmpty ? 'user' : username,
        email: email,
        tag: _tagFrom(email),
      );
      await _local.cacheUser(user);
      return Success(user);
    } catch (_) {
      return const Error(ServerFailure());
    }
  }

  @override
  Future<Result<UserEntity>> signUp({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      final user = UserModel(
        id: _idFrom(email),
        username: username,
        email: email,
        tag: _tagFrom(username),
      );
      await _local.cacheUser(user);
      return Success(user);
    } catch (_) {
      return const Error(ServerFailure());
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _local.clear();
      return const Success(null);
    } catch (_) {
      return const Error(CacheFailure());
    }
  }

  @override
  Future<Result<UserEntity?>> currentUser() async {
    try {
      final user = await _local.getCachedUser();
      return Success(user);
    } catch (_) {
      return const Error(CacheFailure());
    }
  }
}

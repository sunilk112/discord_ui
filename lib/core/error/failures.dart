import 'package:equatable/equatable.dart';

/// Base type for all domain-level failures. Use cases and repositories return
/// these instead of throwing, so the presentation layer can react predictably.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// A failure originating from a (mock) remote/local data source.
class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Something went wrong. Try again.']);
}

/// Invalid credentials / unauthenticated.
class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Invalid email or password.']);
}

/// Local cache / persistence problem.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not read local data.']);
}

/// Input validation failure surfaced from the domain layer.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

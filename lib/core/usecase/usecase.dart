import '../utils/result.dart';

/// Contract every use case implements. Keeps the application layer uniform:
/// each use case is a single callable unit of business logic.
///
/// [T] is the success payload, [Params] the input. Use [NoParams] when the
/// use case takes no input.
abstract class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

class NoParams {
  const NoParams();
}

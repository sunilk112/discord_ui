import '../error/failures.dart';

/// A lightweight functional result type — avoids pulling in `dartz` while still
/// forcing the caller to handle both the success and failure paths.
///
/// Use cases and repositories return `Result<T>` instead of throwing.
sealed class Result<T> {
  const Result();

  /// Fold over both branches.
  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) failure,
  }) {
    final self = this;
    return switch (self) {
      Success<T>() => success(self.data),
      Error<T>() => failure(self.failure),
    };
  }

  bool get isSuccess => this is Success<T>;
}

class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

class Error<T> extends Result<T> {
  const Error(this.failure);
  final Failure failure;
}

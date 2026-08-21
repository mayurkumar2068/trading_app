import 'failures.dart';

/// A minimal Result type — success xor failure, never both.
///
/// Deliberately hand-rolled instead of pulling in a package: this app
/// needs exactly two constructors and a few combinators, and a dependency
/// for that would be ceremony (see the "no code generation" decision).
sealed class Result<T, F extends AppFailure> {
  const Result();

  const factory Result.success(T value) = Success<T, F>;
  const factory Result.failure(F failure) = Failure<T, F>;

  bool get isSuccess => this is Success<T, F>;
  bool get isFailure => this is Failure<T, F>;

  T? get valueOrNull => switch (this) {
        Success<T, F>(:final value) => value,
        Failure<T, F>() => null,
      };

  F? get failureOrNull => switch (this) {
        Success<T, F>() => null,
        Failure<T, F>(:final failure) => failure,
      };

  R fold<R>(R Function(T value) onSuccess, R Function(F failure) onFailure) {
    return switch (this) {
      Success<T, F>(:final value) => onSuccess(value),
      Failure<T, F>(:final failure) => onFailure(failure),
    };
  }
}

final class Success<T, F extends AppFailure> extends Result<T, F> {
  const Success(this.value);
  final T value;
}

final class Failure<T, F extends AppFailure> extends Result<T, F> {
  const Failure(this.failure);
  final F failure;
}

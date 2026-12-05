/// Discriminated result wrapper returned by repositories.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T? get dataOrNull => switch (this) {
        Success<T>(:final data) => data,
        Failure<T>() => null,
      };

  R when<R>({
    required R Function(T data) success,
    required R Function(Failure<T> failure) failure,
  }) {
    return switch (this) {
      Success<T>(:final data) => success(data),
      final Failure<T> f => failure(f),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.data, {this.fromCache = false});

  final T data;
  final bool fromCache;
}

final class Failure<T> extends Result<T> {
  const Failure(
    this.message, {
    this.isOffline = false,
    this.statusCode,
    this.cause,
  });

  final String message;
  final bool isOffline;
  final int? statusCode;
  final Object? cause;
}

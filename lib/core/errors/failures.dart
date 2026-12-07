import 'package:equatable/equatable.dart';

/// Domain-layer failures returned by Repositories and UseCases.
sealed class Failure extends Equatable {
  final String message;
  final int? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'You appear to be offline. Check your connection and retry.',
  ]);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([
    super.message = 'The server took too long to respond. Please retry.',
  ]);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'Authentication required. Please sign in again.',
  ]) : super(code: 401);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Local storage error occurred.']);
}

class InvalidStateFailure extends Failure {
  const InvalidStateFailure(super.message) : super(code: 409);
}

class UnexpectedResponseFailure extends Failure {
  const UnexpectedResponseFailure([
    super.message = 'Unexpected data received from server.',
  ]);
}

/// Functional result wrapper for Clean Architecture UseCases & Repositories.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is ErrorResult<T>;

  R fold<R>({
    required R Function(Failure failure) onFailure,
    required R Function(T data) onSuccess,
  }) {
    return switch (this) {
      Success<T>(data: final d) => onSuccess(d),
      ErrorResult<T>(failure: final f) => onFailure(f),
    };
  }
}

final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

final class ErrorResult<T> extends Result<T> {
  final Failure failure;
  const ErrorResult(this.failure);
}

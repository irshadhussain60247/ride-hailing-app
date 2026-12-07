/// Data-layer exceptions thrown by DataSources and caught by Repositories.
sealed class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  @override
  String toString() => '$runtimeType(statusCode: $statusCode, message: $message)';
}

class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode});
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection detected.']);
}

class TimeoutException extends AppException {
  const TimeoutException([
    super.message = 'Request timed out. Please try again.',
  ]);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Session expired. Please sign in again.',
  ]) : super(statusCode: 401);
}

class CacheException extends AppException {
  const CacheException([super.message = 'Failed to read or write local cache.']);
}

class InvalidRideStateException extends AppException {
  const InvalidRideStateException(super.message) : super(statusCode: 409);
}

class UnexpectedResponseException extends AppException {
  const UnexpectedResponseException([
    super.message = 'Received an unexpected response from the server.',
  ]);
}

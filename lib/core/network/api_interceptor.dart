import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/app_constants.dart';
import '../services/local_storage_service.dart';

/// Injects bearer token, environment metadata, and logs requests/responses.
class ApiInterceptor extends Interceptor {
  final LocalStorageService _storage;

  ApiInterceptor(this._storage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.getAuthToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['Accept'] = 'application/json';
    options.headers['Content-Type'] = 'application/json';

    if (kDebugMode) {
      debugPrint('[DIO ->] ${options.method} ${options.path}');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '[DIO <-] ${response.statusCode} ${response.requestOptions.path}',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '[DIO !!] ${err.type.name} ${err.response?.statusCode} ${err.requestOptions.path}: ${err.message}',
      );
    }
    handler.next(err);
  }
}

/// Retries idempotent or transient-failed requests with exponential backoff.
class RetryInterceptor extends Interceptor {
  final Dio _dio;
  final int maxRetries;
  final Duration initialDelay;

  RetryInterceptor(
    this._dio, {
    this.maxRetries = AppConstants.maxRetryAttempts,
    this.initialDelay = AppConstants.initialRetryDelay,
  });

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final attempt = (err.requestOptions.extra['retry_attempt'] as int?) ?? 0;

    final isTransient = err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        (err.response?.statusCode != null && err.response!.statusCode! >= 500);

    // Only retry POST if it carries an Idempotency-Key so we never double-book.
    final isSafeMethod = err.requestOptions.method.toUpperCase() == 'GET' ||
        err.requestOptions.headers.containsKey('Idempotency-Key');

    if (isTransient && isSafeMethod && attempt < maxRetries) {
      final nextAttempt = attempt + 1;
      final delay = initialDelay * (1 << attempt); // 500ms, 1000ms, 2000ms
      await Future<void>.delayed(delay);

      final options = err.requestOptions;
      options.extra['retry_attempt'] = nextAttempt;
      try {
        final response = await _dio.fetch(options);
        return handler.resolve(response);
      } on DioException catch (retryErr) {
        return handler.next(retryErr);
      }
    }

    handler.next(err);
  }
}

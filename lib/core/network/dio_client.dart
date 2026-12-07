import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';
import '../services/local_storage_service.dart';
import 'api_interceptor.dart';

/// Configured Dio HTTP client wrapper with auth, retry, and optional mock interceptor.
class DioClient {
  final Dio _dio;

  DioClient({
    required LocalStorageService storage,
    Interceptor? mockBackendInterceptor,
    Dio? dio,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiEndpoints.baseUrl,
                connectTimeout: AppConstants.connectTimeout,
                receiveTimeout: AppConstants.receiveTimeout,
                sendTimeout: AppConstants.sendTimeout,
              ),
            ) {
    _dio.interceptors.add(ApiInterceptor(storage));
    if (mockBackendInterceptor != null) {
      _dio.interceptors.add(mockBackendInterceptor);
    }
    _dio.interceptors.add(RetryInterceptor(_dio));
  }

  Dio get rawDio => _dio;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  AppException _mapDioException(DioException e) {
    if (e.error is AppException) {
      return e.error as AppException;
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutException();
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final data = e.response?.data;
        final serverMsg = (data is Map<String, dynamic>)
            ? (data['message'] as String? ?? 'Server error occurred.')
            : 'Server error occurred.';
        if (status == 401) {
          return UnauthorizedException(serverMsg);
        }
        if (status == 409) {
          return InvalidRideStateException(serverMsg);
        }
        return ServerException(serverMsg, statusCode: status);
      case DioExceptionType.cancel:
        return const ServerException('Request was cancelled.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return ServerException(e.message ?? 'Unexpected network error.');
    }
  }
}

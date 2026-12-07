import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/local/auth_local_data_source.dart';
import '../../data/datasources/local/ride_local_data_source.dart';
import '../../data/datasources/remote/auth_remote_data_source.dart';
import '../../data/datasources/remote/mock_backend_interceptor.dart';
import '../../data/datasources/remote/mock_websocket_service.dart';
import '../../data/datasources/remote/ride_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/ride_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/ride_repository.dart';
import '../../domain/usecases/auth/get_current_user_usecase.dart';
import '../../domain/usecases/ride/cancel_ride_usecase.dart';
import '../../domain/usecases/ride/create_ride_usecase.dart';
import '../../domain/usecases/ride/estimate_fare_usecase.dart';
import '../../domain/usecases/ride/get_nearby_drivers_usecase.dart';
import '../../domain/usecases/ride/get_ride_details_usecase.dart';
import '../constants/api_endpoints.dart';
import '../network/dio_client.dart';
import '../network/realtime_socket_service.dart';
import '../services/local_storage_service.dart';

/// Overridden at app startup in `main.dart` with the initialized SharedPreferences instance.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService(prefs: ref.watch(sharedPreferencesProvider));
});

final mockBackendInterceptorProvider = Provider<MockBackendInterceptor>((ref) {
  return MockBackendInterceptor();
});

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient(
    storage: ref.watch(localStorageServiceProvider),
    mockBackendInterceptor: ApiEndpoints.useMockBackend
        ? ref.watch(mockBackendInterceptorProvider)
        : null,
  );
});

final realtimeSocketServiceProvider = Provider<RealtimeSocketService>((ref) {
  final service = MockWebSocketService(
    backendStore: ApiEndpoints.useMockBackend
        ? ref.watch(mockBackendInterceptorProvider)
        : null,
  );
  ref.onDispose(service.dispose);
  return service;
});

// DataSources
final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  return AuthLocalDataSource(ref.watch(localStorageServiceProvider));
});

final rideLocalDataSourceProvider = Provider<RideLocalDataSource>((ref) {
  return RideLocalDataSource(ref.watch(localStorageServiceProvider));
});

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(ref.watch(dioClientProvider));
});

final rideRemoteDataSourceProvider = Provider<RideRemoteDataSource>((ref) {
  return RideRemoteDataSource(ref.watch(dioClientProvider));
});

// Repositories
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remote: ref.watch(authRemoteDataSourceProvider),
    local: ref.watch(authLocalDataSourceProvider),
  );
});

final rideRepositoryProvider = Provider<RideRepository>((ref) {
  return RideRepositoryImpl(
    remote: ref.watch(rideRemoteDataSourceProvider),
    local: ref.watch(rideLocalDataSourceProvider),
    socket: ref.watch(realtimeSocketServiceProvider),
  );
});

// UseCases
final getCurrentUserUseCaseProvider = Provider<GetCurrentUserUseCase>((ref) {
  return GetCurrentUserUseCase(ref.watch(authRepositoryProvider));
});

final estimateFareUseCaseProvider = Provider<EstimateFareUseCase>((ref) {
  return EstimateFareUseCase(ref.watch(rideRepositoryProvider));
});

final createRideUseCaseProvider = Provider<CreateRideUseCase>((ref) {
  return CreateRideUseCase(ref.watch(rideRepositoryProvider));
});

final getRideDetailsUseCaseProvider = Provider<GetRideDetailsUseCase>((ref) {
  return GetRideDetailsUseCase(ref.watch(rideRepositoryProvider));
});

final cancelRideUseCaseProvider = Provider<CancelRideUseCase>((ref) {
  return CancelRideUseCase(ref.watch(rideRepositoryProvider));
});

final getNearbyDriversUseCaseProvider = Provider<GetNearbyDriversUseCase>((ref) {
  return GetNearbyDriversUseCase(ref.watch(rideRepositoryProvider));
});

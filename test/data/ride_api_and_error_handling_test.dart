import 'package:flutter_test/flutter_test.dart';
import 'package:ride_hailing_app/core/errors/failures.dart';
import 'package:ride_hailing_app/core/network/dio_client.dart';
import 'package:ride_hailing_app/core/services/local_storage_service.dart';
import 'package:ride_hailing_app/data/datasources/local/ride_local_data_source.dart';
import 'package:ride_hailing_app/data/datasources/remote/mock_backend_interceptor.dart';
import 'package:ride_hailing_app/data/datasources/remote/mock_websocket_service.dart';
import 'package:ride_hailing_app/data/datasources/remote/ride_remote_data_source.dart';
import 'package:ride_hailing_app/data/repositories/ride_repository_impl.dart';
import 'package:ride_hailing_app/domain/entities/location_entity.dart';
import 'package:ride_hailing_app/domain/entities/ride_entity.dart';
import 'package:ride_hailing_app/domain/usecases/ride/cancel_ride_usecase.dart';
import 'package:ride_hailing_app/domain/usecases/ride/estimate_fare_usecase.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late MockBackendInterceptor mockBackend;
  late RideRepositoryImpl repository;
  late EstimateFareUseCase estimateFareUseCase;
  late CancelRideUseCase cancelRideUseCase;

  const pickup = LocationEntity(
    id: 'p1',
    name: 'Market St',
    address: '100 Market St',
    latitude: 37.7749,
    longitude: -122.4194,
  );
  const destination = LocationEntity(
    id: 'd1',
    name: 'SFO Airport',
    address: 'San Francisco, CA 94128',
    latitude: 37.6213,
    longitude: -122.3790,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorageService(prefs: prefs);
    mockBackend = MockBackendInterceptor(simulatedLatency: Duration.zero);
    final dioClient = DioClient(
      storage: storage,
      mockBackendInterceptor: mockBackend,
    );
    final socket = MockWebSocketService(backendStore: mockBackend);
    repository = RideRepositoryImpl(
      remote: RideRemoteDataSource(dioClient),
      local: RideLocalDataSource(storage),
      socket: socket,
    );
    estimateFareUseCase = EstimateFareUseCase(repository);
    cancelRideUseCase = CancelRideUseCase(repository);
  });

  group('Fare estimation logic', () {
    test('calculates distance, duration, and 4 ordered categories', () async {
      final result = await estimateFareUseCase(
        const EstimateFareParams(pickup: pickup, destination: destination),
      );

      expect(result.isSuccess, isTrue);
      result.fold(
        onFailure: (f) => fail('Expected success, got ${f.message}'),
        onSuccess: (estimate) {
          expect(estimate.distanceKm, greaterThan(15.0));
          expect(estimate.durationMinutes, greaterThan(20));
          expect(estimate.categories.length, 4);
          expect(
            estimate.categories[0].estimatedFare,
            lessThan(estimate.categories[3].estimatedFare),
          );
        },
      );
    });

    test('rejects identical pickup and destination', () async {
      final result = await estimateFareUseCase(
        const EstimateFareParams(pickup: pickup, destination: pickup),
      );
      expect(result.isFailure, isTrue);
      result.fold(
        onFailure: (f) => expect(f, isA<InvalidStateFailure>()),
        onSuccess: (_) => fail('Expected failure'),
      );
    });
  });

  group('Idempotency & Ride Cancellation', () {
    test('returns same ride when createRide is called twice with same Idempotency-Key',
        () async {
      final est = await repository.estimateFares(
        pickup: pickup,
        destination: destination,
      );
      final category = (est as Success).data.categories.first;

      final first = await repository.createRide(
        pickup: pickup,
        destination: destination,
        category: category,
        idempotencyKey: 'idem-key-123',
        paymentMethod: 'Visa •••• 4242',
      );
      final second = await repository.createRide(
        pickup: pickup,
        destination: destination,
        category: category,
        idempotencyKey: 'idem-key-123',
        paymentMethod: 'Visa •••• 4242',
      );

      final firstRide = (first as Success<RideEntity>).data;
      final secondRide = (second as Success<RideEntity>).data;
      expect(firstRide.id, equals(secondRide.id));
    });

    test('blocks cancelling an already completed ride', () async {
      final result = await cancelRideUseCase(
        const CancelRideParams(
          rideId: 'ride_done',
          currentStatus: RideStatus.completed,
        ),
      );

      expect(result.isFailure, isTrue);
      result.fold(
        onFailure: (f) => expect(f, isA<InvalidStateFailure>()),
        onSuccess: (_) => fail('Expected InvalidStateFailure'),
      );
    });
  });

  group('API error handling', () {
    test('maps offline connectionError to NetworkFailure', () async {
      mockBackend.simulateOffline = true;
      final result = await repository.estimateFares(
        pickup: pickup,
        destination: destination,
      );
      expect(result.isFailure, isTrue);
      result.fold(
        onFailure: (f) => expect(f, isA<NetworkFailure>()),
        onSuccess: (_) => fail('Expected NetworkFailure'),
      );
    });

    test('maps malformed API response to UnexpectedResponseFailure', () async {
      mockBackend.simulateUnexpectedResponse = true;
      final result = await repository.estimateFares(
        pickup: pickup,
        destination: destination,
      );
      expect(result.isFailure, isTrue);
      result.fold(
        onFailure: (f) => expect(f, isA<UnexpectedResponseFailure>()),
        onSuccess: (_) => fail('Expected UnexpectedResponseFailure'),
      );
    });
  });
}

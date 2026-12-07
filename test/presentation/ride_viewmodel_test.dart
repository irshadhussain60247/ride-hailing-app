import 'package:flutter_test/flutter_test.dart';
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
import 'package:ride_hailing_app/domain/usecases/ride/create_ride_usecase.dart';
import 'package:ride_hailing_app/domain/usecases/ride/estimate_fare_usecase.dart';
import 'package:ride_hailing_app/domain/usecases/ride/get_nearby_drivers_usecase.dart';
import 'package:ride_hailing_app/domain/usecases/ride/get_ride_details_usecase.dart';
import 'package:ride_hailing_app/presentation/viewmodels/ride_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late RideViewModel viewModel;
  late MockWebSocketService socket;

  const destination = LocationEntity(
    id: 'loc_ferry',
    name: 'Ferry Building',
    address: '1 Ferry Building, San Francisco',
    latitude: 37.7955,
    longitude: -122.3937,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorageService(prefs: prefs);
    final mockBackend = MockBackendInterceptor(simulatedLatency: Duration.zero);
    final dio = DioClient(
      storage: storage,
      mockBackendInterceptor: mockBackend,
    );
    socket = MockWebSocketService(backendStore: mockBackend);
    final repo = RideRepositoryImpl(
      remote: RideRemoteDataSource(dio),
      local: RideLocalDataSource(storage),
      socket: socket,
    );

    viewModel = RideViewModel(
      repository: repo,
      estimateFareUseCase: EstimateFareUseCase(repo),
      createRideUseCase: CreateRideUseCase(repo),
      getRideDetailsUseCase: GetRideDetailsUseCase(repo),
      cancelRideUseCase: CancelRideUseCase(repo),
      getNearbyDriversUseCase: GetNearbyDriversUseCase(repo),
    );
  });

  tearDown(() {
    socket.dispose();
  });

  test('RideViewModel completes booking flow and prevents double-tap',
      () async {
    viewModel.setDestination(destination);
    final estimated = await viewModel.estimateFares();
    expect(estimated, isTrue);
    expect(viewModel.state.selectedCategory, isNotNull);

    // Fire two concurrent bookRide calls (simulating rapid double-tap)
    final results = await Future.wait([
      viewModel.bookRide(),
      viewModel.bookRide(),
    ]);

    // Exactly one succeeds; the second is blocked by isBooking lock
    expect(results.where((r) => r == true).length, 1);
    expect(results.where((r) => r == false).length, 1);
    expect(viewModel.state.activeRide, isNotNull);
    expect(viewModel.state.activeRide!.status, RideStatus.requested);

    // Cancel active ride cleanly
    final cancelled = await viewModel.cancelActiveRide(reason: 'Test cancel');
    expect(cancelled, isTrue);
    expect(viewModel.state.activeRide!.status, RideStatus.cancelledByRider);
  });

  test('RideViewModel validates promo codes and tip amount', () async {
    viewModel.setDestination(destination);
    await viewModel.estimateFares();

    expect(viewModel.applyPromoCode('INVALID'), isFalse);
    expect(viewModel.state.errorMessage, isNotNull);

    expect(viewModel.applyPromoCode('WELCOME20'), isTrue);
    expect(viewModel.state.promoCode, 'WELCOME20');
    expect(viewModel.state.promoDiscount, greaterThan(0));

    viewModel.setTipAmount(5.0);
    expect(viewModel.state.tipAmount, 5.0);
  });
}

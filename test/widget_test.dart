import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ride_hailing_app/core/di/injection_container.dart';
import 'package:ride_hailing_app/core/routes/route_generator.dart';
import 'package:ride_hailing_app/core/services/local_storage_service.dart';
import 'package:ride_hailing_app/core/theme/app_theme.dart';
import 'package:ride_hailing_app/data/datasources/remote/mock_backend_interceptor.dart';
import 'package:ride_hailing_app/domain/entities/location_entity.dart';
import 'package:ride_hailing_app/presentation/providers/ride_provider.dart';
import 'package:ride_hailing_app/presentation/views/booking/ride_selection_view.dart';
import 'package:ride_hailing_app/presentation/views/home/home_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Widget buildTestApp(Widget home, {MockBackendInterceptor? mockBackend}) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        localStorageServiceProvider.overrideWithValue(
          LocalStorageService(prefs: prefs, enableSecureStorage: false),
        ),
        mockBackendInterceptorProvider.overrideWithValue(
          mockBackend ?? MockBackendInterceptor(simulatedLatency: Duration.zero),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        onGenerateRoute: RouteGenerator.generateRoute,
        home: home,
      ),
    );
  }

  testWidgets('HomeView renders map, greeting, and popular destinations',
      (tester) async {
    await tester.pumpWidget(buildTestApp(const HomeView()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Where are you going?'), findsOneWidget);
    expect(find.text('SFO International Airport'), findsOneWidget);
    expect(find.text('Ferry Building Marketplace'), findsOneWidget);
    expect(find.text('4 drivers nearby'), findsOneWidget);
  });

  testWidgets(
      'RideSelectionView estimates fares, displays categories, and selects RideX',
      (tester) async {
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        localStorageServiceProvider.overrideWithValue(
          LocalStorageService(prefs: prefs, enableSecureStorage: false),
        ),
        mockBackendInterceptorProvider.overrideWithValue(
          MockBackendInterceptor(simulatedLatency: Duration.zero),
        ),
      ],
    );

    container.read(rideViewModelProvider.notifier).setDestination(
          const LocationEntity(
            id: 'loc_sfo',
            name: 'SFO International Airport',
            address: 'San Francisco, CA 94128',
            latitude: 37.6213,
            longitude: -122.3790,
          ),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          onGenerateRoute: RouteGenerator.generateRoute,
          home: const RideSelectionView(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Choose a Ride'), findsOneWidget);
    expect(find.text('RideX'), findsOneWidget);
    expect(find.text('Comfort'), findsOneWidget);
    expect(find.text('RideXL'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -150));
    await tester.pump();
    expect(find.text('Black'), findsOneWidget);
    expect(find.text('Continue with RideX'), findsOneWidget);

    // Tap Comfort and verify CTA updates
    await tester.tap(find.text('Comfort'));
    await tester.pump();
    expect(find.text('Continue with Comfort'), findsOneWidget);

    container.dispose();
  });
}

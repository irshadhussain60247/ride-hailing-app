import 'package:flutter/material.dart';
import '../../presentation/views/booking/booking_confirmation_view.dart';
import '../../presentation/views/booking/location_search_view.dart';
import '../../presentation/views/booking/ride_selection_view.dart';
import '../../presentation/views/home/home_view.dart';
import '../../presentation/views/ride/driver_assigned_view.dart';
import '../../presentation/views/ride/live_tracking_view.dart';
import '../../presentation/views/ride/ride_summary_view.dart';
import '../../presentation/views/ride/searching_driver_view.dart';
import '../../presentation/views/ride/vehicle_details_view.dart';
import '../../presentation/views/splash/splash_view.dart';
import 'app_routes.dart';

/// Dynamic MaterialPageRoute builder for named navigation.
abstract final class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      AppRoutes.splash => const SplashView(),
      AppRoutes.home => const HomeView(),
      AppRoutes.locationSearch => const LocationSearchView(),
      AppRoutes.rideSelection => const RideSelectionView(),
      AppRoutes.bookingConfirmation => const BookingConfirmationView(),
      AppRoutes.searchingDriver => const SearchingDriverView(),
      AppRoutes.driverAssigned => const DriverAssignedView(),
      AppRoutes.liveTracking => const LiveTrackingView(),
      AppRoutes.vehicleDetails => const VehicleDetailsView(),
      AppRoutes.rideSummary => const RideSummaryView(),
      _ => const HomeView(),
    };

    return MaterialPageRoute<dynamic>(
      builder: (_) => page,
      settings: settings,
    );
  }
}

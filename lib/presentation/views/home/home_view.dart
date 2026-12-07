import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/injection_container.dart';
import '../../../core/routes/app_routes.dart';
import '../../../domain/entities/location_entity.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ride_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/home/home_bottom_sheet.dart';
import '../../widgets/home/home_top_bar.dart';
import '../../widgets/home/reliability_lab_sheet.dart';
import '../../widgets/home/ride_history_sheet.dart';
import '../../widgets/ride/ride_map_widget.dart';

/// Main Home Screen with interactive map, nearby drivers, and destination trigger.
class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  static const _quickPlaces = [
    LocationEntity(
      id: 'loc_sfo',
      name: 'SFO International Airport',
      address: 'San Francisco, CA 94128',
      latitude: 37.6213,
      longitude: -122.3790,
    ),
    LocationEntity(
      id: 'loc_ferry',
      name: 'Ferry Building Marketplace',
      address: '1 Ferry Building, San Francisco, CA',
      latitude: 37.7955,
      longitude: -122.3937,
    ),
    LocationEntity(
      id: 'loc_ggp',
      name: 'Golden Gate Park',
      address: '501 Stanyan St, San Francisco, CA',
      latitude: 37.7694,
      longitude: -122.4862,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final vm = ref.read(rideViewModelProvider.notifier);
        vm.loadNearbyDrivers();
        vm.loadRideHistory();
      }
    });
  }

  void _openQuickDestination(LocationEntity dest) {
    ref.read(rideViewModelProvider.notifier).setDestination(dest);
    Navigator.of(context).pushNamed(AppRoutes.rideSelection);
  }

  @override
  Widget build(BuildContext context) {
    final rideState = ref.watch(rideViewModelProvider);
    final authState = ref.watch(authViewModelProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          RideMapWidget(
            pickup: rideState.pickup,
            destination: rideState.destination,
            nearbyDrivers: rideState.nearbyDrivers,
          ),
          HomeTopBar(
            riderFirstName: authState.user?.name.split(' ').first ?? 'Rider',
            isDark: isDark,
            onHistoryTap: () => RideHistorySheet.show(
              context,
              ref.read(rideViewModelProvider).rideHistory,
            ),
            onReliabilityLabTap: () => ReliabilityLabSheet.show(
              context,
              ref.read(mockBackendInterceptorProvider),
            ),
            onThemeToggleTap: () =>
                ref.read(themeProvider.notifier).toggleTheme(!isDark),
          ),
          HomeBottomSheet(
            isLoadingDrivers: rideState.isLoadingDrivers,
            nearbyDriversCount: rideState.nearbyDrivers.length,
            quickPlaces: _quickPlaces,
            onSearchTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.locationSearch),
            onPlaceTap: _openQuickDestination,
          ),
        ],
      ),
    );
  }
}

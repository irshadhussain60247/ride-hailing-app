import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/network/realtime_socket_service.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/ride_entity.dart';
import '../../providers/ride_provider.dart';
import '../../states/ride_state.dart';
import '../../widgets/app_widgets/app_button.dart';
import '../../widgets/app_widgets/app_status_pill.dart';
import '../../widgets/ride/driver_card_widget.dart';
import '../../widgets/ride/driver_chat_sheet.dart';
import '../../widgets/ride/driver_waiting_banner.dart';
import '../../widgets/ride/ride_map_widget.dart';
import '../../widgets/ride/ride_status_stepper.dart';
import '../../widgets/ride/stale_gps_banner.dart';

/// Real-time ride tracking screen with stale-GPS watchdog, pickup confirmation,
/// driver cancel recovery, and live map updates.
class LiveTrackingView extends ConsumerStatefulWidget {
  const LiveTrackingView({super.key});

  @override
  ConsumerState<LiveTrackingView> createState() => _LiveTrackingViewState();
}

class _LiveTrackingViewState extends ConsumerState<LiveTrackingView> {
  bool _dropLocationSimulated = false;

  @override
  Widget build(BuildContext context) {
    ref.listen<RideUiStateStatusWrapper>(
      rideViewModelProvider
          .select((s) => RideUiStateStatusWrapper(s.activeRide?.status)),
      (prev, next) {
        if (!context.mounted) return;
        if (next.status == RideStatus.completed) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.rideSummary);
        } else if (next.status == RideStatus.cancelledByRider) {
          Navigator.of(context).popUntil(
            (route) => route.settings.name == AppRoutes.home || route.isFirst,
          );
        } else if (next.status == RideStatus.cancelledByDriver) {
          _showDriverCancelledDialog(context);
        }
      },
    );

    final state = ref.watch(rideViewModelProvider);
    final ride = state.activeRide;
    final driver = ride?.driver;
    final isInProgress = ride?.status == RideStatus.inProgress;
    final isWaiting = ride?.status == RideStatus.driverWaiting;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Stack(
          children: [
            RideMapWidget(
              pickup: state.pickup,
              destination: state.destination,
              assignedDriver: driver,
              showRoute: true,
              driverProgress: state.simulatedDriverProgress,
              isTripInProgress: isInProgress,
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppStatusPill(
                          icon: Icons.sensors_rounded,
                          iconColor: state.socketConnectionState ==
                                  SocketConnectionState.connected
                              ? AppColors.success
                              : AppColors.warning,
                          label: ride?.status.displayLabel ?? 'Tracking',
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Simulate Edge Cases',
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.surfaceDark
                                  : AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.borderDark
                                    : AppColors.borderLight,
                              ),
                            ),
                            child:
                                const Icon(Icons.bug_report_outlined, size: 20),
                          ),
                          onSelected: (value) {
                            final vm = ref.read(rideViewModelProvider.notifier);
                            if (value == 'driver_cancel') {
                              vm.simulateDriverCancel();
                            } else if (value == 'toggle_gps') {
                              setState(() {
                                _dropLocationSimulated =
                                    !_dropLocationSimulated;
                              });
                              vm.simulateLocationDropout(_dropLocationSimulated);
                            }
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: 'driver_cancel',
                              child: Text('Simulate Driver Cancel'),
                            ),
                            PopupMenuItem(
                              value: 'toggle_gps',
                              child: Text(
                                _dropLocationSimulated
                                    ? 'Resume Driver GPS'
                                    : 'Simulate GPS Dropout (8s)',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (state.isDriverLocationStale) ...[
                      AppSizes.gapSm,
                      const StaleGpsBanner(),
                    ],
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  decoration: BoxDecoration(
                    color:
                        isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppSizes.radiusXl),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 28,
                        offset: const Offset(0, -8),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: AppColors.borderLight,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        RideStatusStepper(
                          status: ride?.status ?? RideStatus.driverArriving,
                        ),
                        AppSizes.gapMd,
                        if (isWaiting) ...[
                          DriverWaitingBanner(
                            driverName: driver?.name ?? 'your driver',
                            pickupName: state.pickup.name,
                            pickupPin: state.pickupPin,
                            isStarting: state.infoBanner != null,
                            onConfirmPickup: () => ref
                                .read(rideViewModelProvider.notifier)
                                .confirmPickupAndStartRide(),
                          ),
                          AppSizes.gapMd,
                        ] else ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  isInProgress
                                      ? 'Heading to ${state.destination?.name ?? 'destination'}'
                                      : 'Driver is arriving at pickup • PIN ${state.pickupPin}',
                                  style: AppTypography.heading(context),
                                ),
                              ),
                              if (driver != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.infoSoft,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusPill,
                                    ),
                                  ),
                                  child: Text(
                                    Formatters.etaMinutes(driver.etaMinutes),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryAccent,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          AppSizes.gapSm,
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value:
                                  state.simulatedDriverProgress.clamp(0.05, 1.0),
                              minHeight: 6,
                            ),
                          ),
                          AppSizes.gapXs,
                          Text(
                            isInProgress
                                ? '${(state.simulatedDriverProgress * 100).round()}% of trip completed'
                                : '${(state.simulatedDriverProgress * 100).round()}% of driver approach completed',
                            style: AppTypography.subdesc(context),
                          ),
                          AppSizes.gapMd,
                        ],
                        if (driver != null)
                          DriverCardWidget(
                            driver: driver,
                            onCallTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                      Text('Calling ${driver.phoneNumber}...'),
                                ),
                              );
                            },
                            onMessageTap: () =>
                                DriverChatSheet.show(context, driver),
                          ),
                        AppSizes.gapSm,
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                label: 'Share Trip',
                                variant: AppButtonVariant.ghost,
                                height: AppSizes.buttonHeightSm,
                                icon: Icons.share_location_rounded,
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Live trip link copied for Ride ${ride?.id ?? ''}',
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            if (ride != null && ride.status.isCancellable) ...[
                              AppSizes.gapSm,
                              Expanded(
                                child: AppButton(
                                  label: 'Cancel Ride',
                                  variant: AppButtonVariant.outline,
                                  height: AppSizes.buttonHeightSm,
                                  isLoading: state.isCancelling,
                                  onPressed: () => ref
                                      .read(rideViewModelProvider.notifier)
                                      .cancelActiveRide(
                                        reason: 'Cancelled during pickup',
                                      ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDriverCancelledDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Driver Cancelled'),
        content: const Text(
          'Your driver had to cancel this trip. No cancellation fee was charged. Would you like to request another driver?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(rideViewModelProvider.notifier).resetRideFlow();
              Navigator.of(context).popUntil(
                (route) =>
                    route.settings.name == AppRoutes.home || route.isFirst,
              );
            },
            child: const Text('Back to Home'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final ok =
                  await ref.read(rideViewModelProvider.notifier).bookRide();
              if (ok && context.mounted) {
                Navigator.of(context)
                    .pushReplacementNamed(AppRoutes.searchingDriver);
              }
            },
            child: const Text('Find Another Driver'),
          ),
        ],
      ),
    );
  }
}

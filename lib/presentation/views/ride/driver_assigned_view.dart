import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/ride_entity.dart';
import '../../providers/ride_provider.dart';
import '../../states/ride_state.dart';
import '../../widgets/app_widgets/app_button.dart';
import '../../widgets/ride/driver_card_widget.dart';
import '../../widgets/ride/driver_chat_sheet.dart';
import '../../widgets/ride/ride_map_widget.dart';
import '../../widgets/ride/ride_status_stepper.dart';

/// Driver assigned screen showing driver details, vehicle plate, ETA, and live tracking entry.
class DriverAssignedView extends ConsumerWidget {
  const DriverAssignedView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<RideUiStateStatusWrapper>(
      rideViewModelProvider
          .select((s) => RideUiStateStatusWrapper(s.activeRide?.status)),
      (prev, next) {
        if (!context.mounted) return;
        if (next.status == RideStatus.driverArriving ||
            next.status == RideStatus.inProgress) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.liveTracking);
        } else if (next.status == RideStatus.cancelledByRider) {
          Navigator.of(context).popUntil(
            (route) => route.settings.name == AppRoutes.home || route.isFirst,
          );
        }
      },
    );

    final state = ref.watch(rideViewModelProvider);
    final ride = state.activeRide;
    final driver = ride?.driver;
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
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RideStatusStepper(
                          status: ride?.status ?? RideStatus.driverAssigned,
                        ),
                        AppSizes.gapMd,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Driver Assigned!',
                              style: AppTypography.heading(context),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryAccent
                                    .withValues(alpha: 0.12),
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusPill),
                              ),
                              child: Text(
                                'PIN: ${state.pickupPin}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        AppSizes.gapXs,
                        Text(
                          driver != null
                              ? '${driver.name} is heading to ${state.pickup.name} (${Formatters.etaMinutes(driver.etaMinutes)}).'
                              : 'Preparing driver details...',
                          style: AppTypography.desc(context),
                        ),
                        AppSizes.gapMd,
                        if (driver != null)
                          DriverCardWidget(
                            driver: driver,
                            onCallTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Calling ${driver.phoneNumber}...'),
                                ),
                              );
                            },
                            onMessageTap: () =>
                                DriverChatSheet.show(context, driver),
                          ),
                        AppSizes.gapLg,
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                label: 'Cancel',
                                variant: AppButtonVariant.outline,
                                isLoading: state.isCancelling,
                                onPressed: () => ref
                                    .read(rideViewModelProvider.notifier)
                                    .cancelActiveRide(
                                      reason: 'Cancelled after driver assigned',
                                    ),
                              ),
                            ),
                            AppSizes.gapMd,
                            Expanded(
                              flex: 2,
                              child: AppButton(
                                label: 'Track Live',
                                icon: Icons.navigation_rounded,
                                onPressed: () => Navigator.of(context)
                                    .pushReplacementNamed(AppRoutes.liveTracking),
                              ),
                            ),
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
}

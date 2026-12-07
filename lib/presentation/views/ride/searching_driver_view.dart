import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/network/realtime_socket_service.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/ride_entity.dart';
import '../../providers/ride_provider.dart';
import '../../states/ride_state.dart';
import '../../widgets/app_widgets/app_button.dart';
import '../../widgets/app_widgets/app_status_pill.dart';
import '../../widgets/ride/driver_offer_card.dart';
import '../../widgets/ride/ride_map_widget.dart';
import '../../widgets/ride/ride_status_stepper.dart';

/// Searching for a driver screen with radar animation and live incoming driver offers.
class SearchingDriverView extends ConsumerWidget {
  const SearchingDriverView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<RideUiStateStatusWrapper>(
      rideViewModelProvider
          .select((s) => RideUiStateStatusWrapper(s.activeRide?.status)),
      (prev, next) {
        if (!context.mounted) return;
        if (next.status == RideStatus.driverAssigned) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.driverAssigned);
        } else if (next.status == RideStatus.cancelledByRider) {
          Navigator.of(context).popUntil(
            (route) => route.settings.name == AppRoutes.home || route.isFirst,
          );
        }
      },
    );

    final state = ref.watch(rideViewModelProvider);
    final ride = state.activeRide;
    final offers = state.driverOffers;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldCancel = await _confirmCancel(context);
        if (shouldCancel == true && context.mounted) {
          await ref.read(rideViewModelProvider.notifier).cancelActiveRide(
                reason: 'Cancelled while searching',
              );
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            RideMapWidget(
              pickup: state.pickup,
              destination: state.destination,
              nearbyDrivers: state.nearbyDrivers,
              showSearchRadar: true,
              showRoute: true,
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: AppStatusPill(
                  icon: Icons.circle,
                  iconColor: state.socketConnectionState ==
                          SocketConnectionState.connected
                      ? AppColors.success
                      : AppColors.warning,
                  label: state.socketConnectionState ==
                          SocketConnectionState.connected
                      ? 'Live Dispatch Connected'
                      : 'Connecting...',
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
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RideStatusStepper(
                          status: ride?.status ?? RideStatus.searching,
                        ),
                        AppSizes.gapMd,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                offers.isEmpty
                                    ? 'Finding your ${ride?.category.name ?? 'driver'}...'
                                    : '${offers.length} Driver Offer${offers.length > 1 ? 's' : ''} Received',
                                style: AppTypography.heading(context),
                              ),
                            ),
                            if (offers.isNotEmpty)
                              Text(
                                'Auto-matching...',
                                style: AppTypography.subdesc(context).copyWith(
                                  color: AppColors.primaryAccent,
                                ),
                              ),
                          ],
                        ),
                        AppSizes.gapXs,
                        Text(
                          offers.isEmpty
                              ? 'Broadcasting request to nearby drivers around ${state.pickup.name}.'
                              : 'Accept an offer now or wait for automatic assignment.',
                          style: AppTypography.desc(context),
                        ),
                        AppSizes.gapMd,
                        if (offers.isEmpty)
                          const LinearProgressIndicator()
                        else
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 240),
                            child: ListView.separated(
                              shrinkWrap: true,
                              itemCount: offers.length,
                              separatorBuilder: (_, __) => AppSizes.gapSm,
                              itemBuilder: (ctx, i) {
                                final offer = offers[i];
                                return DriverOfferCard(
                                  offer: offer,
                                  onAccept: () => ref
                                      .read(rideViewModelProvider.notifier)
                                      .acceptDriverOffer(offer),
                                );
                              },
                            ),
                          ),
                        AppSizes.gapLg,
                        AppButton(
                          label: 'Cancel Ride Request',
                          variant: AppButtonVariant.outline,
                          isLoading: state.isCancelling,
                          onPressed: () async {
                            final ok = await _confirmCancel(context);
                            if (ok == true) {
                              await ref
                                  .read(rideViewModelProvider.notifier)
                                  .cancelActiveRide(
                                    reason: 'User cancelled search',
                                  );
                            }
                          },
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

  Future<bool?> _confirmCancel(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Ride?'),
        content: const Text(
          'We are currently matching you with a nearby driver. Are you sure you want to cancel?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep Searching'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }
}

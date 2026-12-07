import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ride_provider.dart';
import '../../widgets/app_widgets/app_background.dart';
import '../../widgets/app_widgets/app_button.dart';
import '../../widgets/app_widgets/app_card.dart';
import '../../widgets/app_widgets/app_feature_chip.dart';
import '../../widgets/app_widgets/app_info_row.dart';
import '../../widgets/ride/driver_chat_sheet.dart';

/// Detailed screen showing full driver profile, vehicle specs, safety badges,
/// and rider trip matching details.
class VehicleDetailsView extends ConsumerWidget {
  const VehicleDetailsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rideState = ref.watch(rideViewModelProvider);
    final authState = ref.watch(authViewModelProvider);
    final ride = rideState.activeRide;
    final driver = ride?.driver;
    final rider = authState.user;

    if (ride == null || driver == null) {
      return AppBackground(
        appBar: AppBar(title: const Text('Vehicle & Driver Details')),
        child: const Center(child: Text('No driver assigned yet.')),
      );
    }

    return AppBackground(
      appBar: AppBar(title: const Text('Vehicle & Driver Details')),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 34,
                            backgroundColor:
                                AppColors.primaryAccent.withValues(alpha: 0.14),
                            child: Text(
                              driver.name[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryAccent,
                              ),
                            ),
                          ),
                          AppSizes.gapLg,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        driver.name,
                                        style: AppTypography.heading(context),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.verified_rounded,
                                      size: 18,
                                      color: AppColors.primaryAccent,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Verified Partner • English, Arabic',
                                  style: AppTypography.subdesc(context),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 16,
                                      color: AppColors.tertiary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${driver.rating.toStringAsFixed(2)} Rating',
                                      style: AppTypography.subtitle(context)
                                          .copyWith(fontSize: 13),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      '• ${driver.totalTrips} Trips',
                                      style: AppTypography.subdesc(context),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      AppSizes.gapLg,
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: 'Call Driver',
                              variant: AppButtonVariant.outline,
                              height: AppSizes.buttonHeightSm,
                              icon: Icons.call_rounded,
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text('Calling ${driver.phoneNumber}...'),
                                  ),
                                );
                              },
                            ),
                          ),
                          AppSizes.gapMd,
                          Expanded(
                            child: AppButton(
                              label: 'Message',
                              height: AppSizes.buttonHeightSm,
                              icon: Icons.chat_bubble_outline_rounded,
                              onPressed: () =>
                                  DriverChatSheet.show(context, driver),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                AppSizes.gapMd,
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vehicle Information',
                        style: AppTypography.subtitle(context),
                      ),
                      AppSizes.gapMd,
                      AppInfoRow(label: 'Model', value: driver.vehicleModel),
                      AppSizes.gapSm,
                      AppInfoRow(label: 'Color', value: driver.vehicleColor),
                      AppSizes.gapSm,
                      AppInfoRow(
                        label: 'License Plate',
                        value: driver.licensePlate,
                      ),
                      AppSizes.gapSm,
                      AppInfoRow(
                        label: 'Ride Tier',
                        value:
                            '${ride.category.name} (${ride.category.seatCapacity} seats)',
                      ),
                      AppSizes.gapMd,
                      const Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          AppFeatureChip(
                            icon: Icons.ac_unit_rounded,
                            label: 'Climate Control',
                          ),
                          AppFeatureChip(
                            icon: Icons.usb_rounded,
                            label: 'USB-C Charging',
                          ),
                          AppFeatureChip(
                            icon: Icons.shield_outlined,
                            label: '5-Star Safety',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                AppSizes.gapMd,
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rider & Trip Verification',
                        style: AppTypography.subtitle(context),
                      ),
                      AppSizes.gapMd,
                      AppInfoRow(
                        label: 'Rider',
                        value: rider?.name ?? 'Alex Morgan',
                      ),
                      AppSizes.gapSm,
                      AppInfoRow(
                        label: 'Rider Phone',
                        value: rider?.phone ?? '+1 (555) 234-8910',
                      ),
                      AppSizes.gapSm,
                      AppInfoRow(
                        label: 'Pickup PIN',
                        value: rideState.pickupPin,
                      ),
                      AppSizes.gapSm,
                      AppInfoRow(label: 'Pickup', value: ride.pickup.name),
                      AppSizes.gapSm,
                      AppInfoRow(
                        label: 'Destination',
                        value: ride.destination.name,
                      ),
                      AppSizes.gapSm,
                      AppInfoRow(
                        label: 'Estimated Fare',
                        value: Formatters.currency(ride.estimatedFare),
                      ),
                      AppSizes.gapSm,
                      AppInfoRow(label: 'Payment', value: ride.paymentMethod),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

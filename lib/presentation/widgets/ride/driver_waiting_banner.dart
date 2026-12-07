import 'package:flutter/material.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../app_widgets/app_button.dart';

/// Highlighted card shown when the driver has arrived at pickup and is waiting
/// for the rider to confirm boarding and start the trip.
class DriverWaitingBanner extends StatelessWidget {
  final String driverName;
  final String pickupName;
  final String pickupPin;
  final bool isStarting;
  final VoidCallback onConfirmPickup;

  const DriverWaitingBanner({
    super.key,
    required this.driverName,
    required this.pickupName,
    required this.pickupPin,
    required this.isStarting,
    required this.onConfirmPickup,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.secondary.withValues(alpha: 0.16),
            AppColors.primaryAccent.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_rounded,
                color: AppColors.secondary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Driver has arrived & is waiting!',
                  style: AppTypography.subtitle(context).copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'PIN $pickupPin',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          AppSizes.gapXs,
          Text(
            'Meet $driverName at $pickupName and tap below to start your trip.',
            style: AppTypography.desc(context),
          ),
          AppSizes.gapMd,
          AppButton(
            label: isStarting
                ? 'Starting Trip...'
                : 'Confirm Pickup & Start Ride',
            variant: AppButtonVariant.secondary,
            icon: Icons.play_arrow_rounded,
            isLoading: isStarting,
            onPressed: onConfirmPickup,
          ),
        ],
      ),
    );
  }
}

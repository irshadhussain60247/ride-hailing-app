import 'package:flutter/material.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/driver_entity.dart';
import '../app_widgets/app_card.dart';

/// Displays assigned driver profile, rating, vehicle info, plate, and ETA.
class DriverCardWidget extends StatelessWidget {
  final DriverEntity driver;
  final VoidCallback? onCallTap;
  final VoidCallback? onMessageTap;

  const DriverCardWidget({
    super.key,
    required this.driver,
    this.onCallTap,
    this.onMessageTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.vehicleDetails),
      padding: const EdgeInsets.all(AppSizes.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primaryAccent.withValues(alpha: 0.14),
                child: Text(
                  driver.name.isNotEmpty ? driver.name[0].toUpperCase() : 'D',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryAccent,
                  ),
                ),
              ),
              AppSizes.gapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(driver.name, style: AppTypography.subtitle(context)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: AppColors.tertiary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${driver.rating.toStringAsFixed(2)} • ${driver.totalTrips} trips',
                          style: AppTypography.subdesc(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: driver.etaMinutes == 0
                      ? AppColors.successSoft
                      : AppColors.infoSoft,
                  borderRadius: BorderRadius.circular(AppSizes.radiusPill),
                ),
                child: Text(
                  driver.etaMinutes == 0
                      ? 'Arrived'
                      : Formatters.etaMinutes(driver.etaMinutes),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: driver.etaMinutes == 0
                        ? AppColors.secondary
                        : AppColors.primaryAccent,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${driver.vehicleColor} ${driver.vehicleModel}',
                      style: AppTypography.desc(context).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariantLight,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Text(
                        driver.licensePlate,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap for full vehicle & driver details ›',
                      style: AppTypography.subdesc(context).copyWith(
                        color: AppColors.primaryAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: onMessageTap,
                    icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                    tooltip: 'Message driver',
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: onCallTap,
                    icon: const Icon(Icons.call_rounded, size: 18),
                    tooltip: 'Call driver',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/driver_offer_entity.dart';
import '../app_widgets/app_card.dart';

/// Card displaying an incoming driver offer with rating, ETA, offered fare, and Accept button.
class DriverOfferCard extends StatelessWidget {
  final DriverOfferEntity offer;
  final VoidCallback onAccept;

  const DriverOfferCard({
    super.key,
    required this.offer,
    required this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primaryAccent.withValues(alpha: 0.14),
            child: Text(
              offer.driver.name[0],
              style: const TextStyle(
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
                Text(
                  '${offer.driver.name} • ★ ${offer.driver.rating.toStringAsFixed(2)}',
                  style: AppTypography.subtitle(context).copyWith(fontSize: 14),
                ),
                Text(
                  '${offer.driver.vehicleModel} • ${Formatters.etaMinutes(offer.etaMinutes)} (${Formatters.distanceKm(offer.distanceAwayKm)})',
                  style: AppTypography.subdesc(context),
                ),
              ],
            ),
          ),
          AppSizes.gapSm,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Formatters.currency(offer.offeredFare),
                style: AppTypography.subtitle(context).copyWith(
                  color: AppColors.primaryAccent,
                ),
              ),
              const SizedBox(height: 4),
              FilledButton(
                onPressed: onAccept,
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: const Text('Accept'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

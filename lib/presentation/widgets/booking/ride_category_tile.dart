import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/ride_category_entity.dart';
import '../app_widgets/app_card.dart';

/// Selectable ride category card displaying vehicle SVG, capacity, ETA, and fare.
class RideCategoryTile extends StatelessWidget {
  final RideCategoryEntity category;
  final bool isSelected;
  final VoidCallback onTap;

  const RideCategoryTile({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  String _assetForCategory(RideCategoryType type) {
    switch (type) {
      case RideCategoryType.economy:
        return 'assets/icons/car_economy.svg';
      case RideCategoryType.comfort:
        return 'assets/icons/car_comfort.svg';
      case RideCategoryType.xl:
        return 'assets/icons/car_xl.svg';
      case RideCategoryType.premium:
        return 'assets/icons/car_vip.svg';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      onTap: onTap,
      borderColor: isSelected
          ? AppColors.primaryAccent
          : (isDark ? AppColors.borderDark : AppColors.borderLight),
      backgroundColor:
          isSelected ? AppColors.primaryAccent.withValues(alpha: 0.08) : null,
      child: Row(
        children: [
          Container(
            width: 58,
            height: 48,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primaryAccent.withValues(alpha: 0.14)
                  : (isDark
                      ? AppColors.surfaceVariantDark
                      : AppColors.surfaceVariantLight),
              borderRadius: BorderRadius.circular(12),
            ),
            child: SvgPicture.asset(
              _assetForCategory(category.type),
              fit: BoxFit.contain,
            ),
          ),
          AppSizes.gapMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(category.name, style: AppTypography.subtitle(context)),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.person_outline_rounded,
                      size: 14,
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textMutedLight,
                    ),
                    Text(
                      '${category.seatCapacity}',
                      style: AppTypography.subdesc(context),
                    ),
                    if (category.badge != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successSoft,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          category.badge!,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${Formatters.etaMinutes(category.etaMinutes)} away • ${category.description}',
                  style: AppTypography.subdesc(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          AppSizes.gapSm,
          Text(
            Formatters.currency(category.estimatedFare),
            style: AppTypography.heading(context),
          ),
        ],
      ),
    );
  }
}

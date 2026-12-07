import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/location_entity.dart';
import '../app_widgets/app_card.dart';

/// Bottom booking sheet on HomeView with nearby driver count, search trigger,
/// and popular destinations.
class HomeBottomSheet extends StatelessWidget {
  final bool isLoadingDrivers;
  final int nearbyDriversCount;
  final List<LocationEntity> quickPlaces;
  final VoidCallback onSearchTap;
  final ValueChanged<LocationEntity> onPlaceTap;

  const HomeBottomSheet({
    super.key,
    required this.isLoadingDrivers,
    required this.nearbyDriversCount,
    required this.quickPlaces,
    required this.onSearchTap,
    required this.onPlaceTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppSizes.radiusXl),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
                    decoration: BoxDecoration(
                      color: AppColors.borderLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                AppSizes.gapMd,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Where are you going?',
                        style: AppTypography.heading(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.successSoft,
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusPill),
                      ),
                      child: Text(
                        isLoadingDrivers
                            ? 'Scanning...'
                            : '$nearbyDriversCount drivers nearby',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
                AppSizes.gapMd,
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.lg,
                    vertical: 14,
                  ),
                  backgroundColor: isDark
                      ? AppColors.surfaceVariantDark
                      : AppColors.surfaceVariantLight,
                  onTap: onSearchTap,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        color: AppColors.primaryAccent,
                      ),
                      AppSizes.gapMd,
                      Expanded(
                        child: Text(
                          'Search pickup or destination...',
                          style: AppTypography.desc(context),
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                    ],
                  ),
                ),
                AppSizes.gapMd,
                Text(
                  'Popular destinations',
                  style: AppTypography.subdesc(context),
                ),
                AppSizes.gapSm,
                ...quickPlaces.map(
                  (place) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: SvgPicture.asset(
                      place.id == 'loc_sfo'
                          ? 'assets/icons/airport.svg'
                          : 'assets/icons/landmark.svg',
                      width: 36,
                      height: 36,
                    ),
                    title: Text(
                      place.name,
                      style: AppTypography.subtitle(context)
                          .copyWith(fontSize: 14),
                    ),
                    subtitle: Text(
                      place.address,
                      style: AppTypography.subdesc(context),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                    onTap: () => onPlaceTap(place),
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

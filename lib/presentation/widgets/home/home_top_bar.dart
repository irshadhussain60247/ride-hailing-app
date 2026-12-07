import 'package:flutter/material.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../app_widgets/app_card.dart';

/// Top overlay bar for HomeView with rider greeting and quick action buttons.
class HomeTopBar extends StatelessWidget {
  final String riderFirstName;
  final bool isDark;
  final VoidCallback onHistoryTap;
  final VoidCallback onReliabilityLabTap;
  final VoidCallback onThemeToggleTap;

  const HomeTopBar({
    super.key,
    required this.riderFirstName,
    required this.isDark,
    required this.onHistoryTap,
    required this.onReliabilityLabTap,
    required this.onThemeToggleTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.lg,
          vertical: AppSizes.sm,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.primaryAccent,
                    child: Icon(Icons.person, size: 16, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Hi, $riderFirstName',
                    style:
                        AppTypography.subtitle(context).copyWith(fontSize: 14),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                AppCard(
                  padding: EdgeInsets.zero,
                  onTap: onHistoryTap,
                  child: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Icon(Icons.history_rounded, size: 20),
                  ),
                ),
                const SizedBox(width: 8),
                AppCard(
                  padding: EdgeInsets.zero,
                  onTap: onReliabilityLabTap,
                  child: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Icon(Icons.science_outlined, size: 20),
                  ),
                ),
                const SizedBox(width: 8),
                AppCard(
                  padding: EdgeInsets.zero,
                  onTap: onThemeToggleTap,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(
                      isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

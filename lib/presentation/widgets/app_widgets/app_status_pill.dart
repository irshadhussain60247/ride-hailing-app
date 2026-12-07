import 'package:flutter/material.dart';
import '../../../core/theme/app_typography.dart';
import 'app_card.dart';

/// Floating status pill displaying a live icon/dot and label over maps.
class AppStatusPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;

  const AppStatusPill({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 8),
          Text(
            label,
            style: AppTypography.subtitle(context).copyWith(fontSize: 13),
          ),
        ],
      ),
    );
  }
}

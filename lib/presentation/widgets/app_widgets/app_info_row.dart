import 'package:flutter/material.dart';
import '../../../core/theme/app_typography.dart';

/// Reusable key-value row used in fare breakdowns, trip receipts, and vehicle details.
class AppInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? valueStyle;

  const AppInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.desc(context)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: valueStyle ??
                AppTypography.subtitle(context).copyWith(fontSize: 14),
          ),
        ),
      ],
    );
  }
}

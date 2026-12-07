import 'package:flutter/material.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/ride_entity.dart';

/// Modal bottom sheet displaying recent completed trips or an empty state.
class RideHistorySheet extends StatelessWidget {
  final List<RideEntity> history;

  const RideHistorySheet({super.key, required this.history});

  static Future<void> show(BuildContext context, List<RideEntity> history) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => RideHistorySheet(history: history),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent Trips', style: AppTypography.heading(context)),
          AppSizes.gapMd,
          if (history.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      size: 40,
                      color: AppColors.textMutedLight,
                    ),
                    AppSizes.gapSm,
                    Text(
                      'No completed trips yet',
                      style: AppTypography.subtitle(context),
                    ),
                    Text(
                      'Your completed rides and receipts will appear here.',
                      style: AppTypography.subdesc(context),
                    ),
                  ],
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: history.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final ride = history[i];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.local_taxi_rounded,
                      color: AppColors.primaryAccent,
                    ),
                    title: Text(ride.destination.name),
                    subtitle: Text(
                      '${ride.category.name} • ${Formatters.dateTimeShort(ride.createdAt)}',
                    ),
                    trailing: Text(
                      Formatters.currency(ride.finalFare ?? ride.estimatedFare),
                      style: AppTypography.subtitle(context),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

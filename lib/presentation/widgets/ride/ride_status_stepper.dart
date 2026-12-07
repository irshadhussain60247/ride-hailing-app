import 'package:flutter/material.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/ride_entity.dart';

/// Visualizes the active ride lifecycle milestones.
class RideStatusStepper extends StatelessWidget {
  final RideStatus status;

  const RideStatusStepper({super.key, required this.status});

  static const _steps = [
    RideStatus.requested,
    RideStatus.searching,
    RideStatus.driverAssigned,
    RideStatus.driverArriving,
    RideStatus.driverWaiting,
    RideStatus.inProgress,
    RideStatus.completed,
  ];

  int get _currentIndex {
    final idx = _steps.indexOf(status);
    return idx == -1 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    final activeIdx = _currentIndex;
    return Row(
      children: List.generate(_steps.length, (index) {
        final isCompleted = index < activeIdx;
        final isCurrent = index == activeIdx;
        final color = (isCompleted || isCurrent)
            ? AppColors.primaryAccent
            : AppColors.borderLight;

        return Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 5,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              if (isCurrent) ...[
                const SizedBox(height: 4),
                Text(
                  _shortLabel(_steps[index]),
                  style: AppTypography.subdesc(context).copyWith(
                    color: AppColors.primaryAccent,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        );
      }),
    );
  }

  String _shortLabel(RideStatus s) {
    switch (s) {
      case RideStatus.requested:
        return 'Requested';
      case RideStatus.searching:
        return 'Searching';
      case RideStatus.driverAssigned:
        return 'Assigned';
      case RideStatus.driverArriving:
        return 'Arriving';
      case RideStatus.driverWaiting:
        return 'Waiting';
      case RideStatus.inProgress:
        return 'On Trip';
      case RideStatus.completed:
        return 'Completed';
      case RideStatus.cancelledByRider:
      case RideStatus.cancelledByDriver:
        return 'Cancelled';
    }
  }
}

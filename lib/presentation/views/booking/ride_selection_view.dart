import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../providers/ride_provider.dart';
import '../../widgets/app_widgets/app_button.dart';
import '../../widgets/app_widgets/app_card.dart';
import '../../widgets/app_widgets/app_error_widget.dart';
import '../../widgets/app_widgets/app_loading_indicator.dart';
import '../../widgets/booking/ride_category_tile.dart';
import '../../widgets/ride/ride_map_widget.dart';

/// Ride category selection with live Fare & ETA display.
class RideSelectionView extends ConsumerStatefulWidget {
  const RideSelectionView({super.key});

  @override
  ConsumerState<RideSelectionView> createState() => _RideSelectionViewState();
}

class _RideSelectionViewState extends ConsumerState<RideSelectionView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(rideViewModelProvider.notifier).estimateFares();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(rideViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Choose a Ride')),
      body: Column(
        children: [
          SizedBox(
            height: 220,
            child: Stack(
              children: [
                RideMapWidget(
                  pickup: state.pickup,
                  destination: state.destination,
                  nearbyDrivers: state.nearbyDrivers,
                  showRoute: true,
                ),
                if (state.fareEstimate != null)
                  Positioned(
                    left: 16,
                    bottom: 12,
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.route_rounded,
                            size: 16,
                            color: AppColors.primaryAccent,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${Formatters.distanceKm(state.fareEstimate!.distanceKm)} • ${Formatters.etaMinutes(state.fareEstimate!.durationMinutes)}',
                            style: AppTypography.subtitle(context)
                                .copyWith(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                child: Builder(
                  builder: (context) {
                    if (state.isEstimating) {
                      return const AppLoadingIndicator(
                        message: 'Calculating fares and driver ETAs...',
                      );
                    }
                    if (state.errorMessage != null &&
                        state.fareEstimate == null) {
                      return AppErrorWidget(
                        message: state.errorMessage!,
                        onRetry: () => ref
                            .read(rideViewModelProvider.notifier)
                            .estimateFares(),
                      );
                    }

                    final estimate = state.fareEstimate;
                    if (estimate == null || estimate.categories.isEmpty) {
                      return AppErrorWidget(
                        message: 'No ride categories available for this route.',
                        onRetry: () => ref
                            .read(rideViewModelProvider.notifier)
                            .estimateFares(),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.all(AppSizes.lg),
                      itemCount: estimate.categories.length,
                      separatorBuilder: (_, __) => AppSizes.gapMd,
                      itemBuilder: (context, index) {
                        final category = estimate.categories[index];
                        return RideCategoryTile(
                          category: category,
                          isSelected:
                              state.selectedCategory?.type == category.type,
                          onTap: () => ref
                              .read(rideViewModelProvider.notifier)
                              .selectCategory(category),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                child: AppButton(
                  label: state.selectedCategory != null
                      ? 'Continue with ${state.selectedCategory!.name}'
                      : 'Select a Ride',
                  onPressed: state.selectedCategory != null
                      ? () => Navigator.of(context)
                          .pushNamed(AppRoutes.bookingConfirmation)
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

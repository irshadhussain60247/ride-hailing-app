import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../providers/ride_provider.dart';
import '../../widgets/app_widgets/app_background.dart';
import '../../widgets/app_widgets/app_button.dart';
import '../../widgets/app_widgets/app_card.dart';
import '../../widgets/app_widgets/app_info_row.dart';

/// Ride completion & itemized fare summary screen with rating and tipping.
class RideSummaryView extends ConsumerStatefulWidget {
  const RideSummaryView({super.key});

  @override
  ConsumerState<RideSummaryView> createState() => _RideSummaryViewState();
}

class _RideSummaryViewState extends ConsumerState<RideSummaryView> {
  int _rating = 5;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(rideViewModelProvider);
    final ride = state.activeRide;
    final baseFare = ride?.finalFare ?? ride?.estimatedFare ?? 0.0;
    final totalWithTip = baseFare + state.tipAmount;

    return PopScope(
      canPop: false,
      child: AppBackground(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Trip Summary'),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.lg),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: const BoxDecoration(
                      color: AppColors.successSoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 40,
                      color: AppColors.secondary,
                    ),
                  ),
                  AppSizes.gapMd,
                  Text('You arrived!', style: AppTypography.title(context)),
                  AppSizes.gapXs,
                  Text(
                    ride?.destination.name ?? 'Destination',
                    style: AppTypography.desc(context),
                  ),
                  AppSizes.gapXl,
                  AppCard(
                    child: Column(
                      children: [
                        Text('Total Fare', style: AppTypography.subdesc(context)),
                        AppSizes.gapXs,
                        Text(
                          Formatters.currency(totalWithTip),
                          style: AppTypography.priceLarge.copyWith(
                            color: AppColors.primaryAccent,
                          ),
                        ),
                        if (state.promoDiscount > 0) ...[
                          AppSizes.gapXs,
                          Text(
                            'Includes -${Formatters.currency(state.promoDiscount)} promo savings',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                        const Divider(height: 28),
                        AppInfoRow(
                          label: 'Category',
                          value: ride?.category.name ?? 'RideX',
                        ),
                        AppSizes.gapSm,
                        AppInfoRow(
                          label: 'Distance',
                          value: Formatters.distanceKm(ride?.distanceKm ?? 0),
                        ),
                        AppSizes.gapSm,
                        AppInfoRow(
                          label: 'Payment',
                          value: ride?.paymentMethod ?? 'Visa •••• 4242',
                        ),
                        if (ride?.driver != null) ...[
                          AppSizes.gapSm,
                          AppInfoRow(
                            label: 'Driver',
                            value: ride!.driver!.name,
                          ),
                        ],
                      ],
                    ),
                  ),
                  AppSizes.gapMd,
                  AppCard(
                    child: Column(
                      children: [
                        Text(
                          'Rate & tip your driver',
                          style: AppTypography.subtitle(context),
                        ),
                        AppSizes.gapSm,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            final star = index + 1;
                            return IconButton(
                              onPressed: () => setState(() => _rating = star),
                              icon: Icon(
                                star <= _rating
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                size: 34,
                                color: AppColors.tertiary,
                              ),
                            );
                          }),
                        ),
                        AppSizes.gapSm,
                        Wrap(
                          spacing: 8,
                          children: [0.0, 2.0, 5.0].map((tip) {
                            final selected = state.tipAmount == tip;
                            return ChoiceChip(
                              label: Text(
                                tip == 0
                                    ? 'No Tip'
                                    : '+${Formatters.currency(tip)}',
                              ),
                              selected: selected,
                              onSelected: (_) => ref
                                  .read(rideViewModelProvider.notifier)
                                  .setTipAmount(tip),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  if (state.errorMessage != null) ...[
                    AppSizes.gapMd,
                    Text(
                      state.errorMessage!,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  AppSizes.gapXl,
                  AppButton(
                    label: 'Done',
                    onPressed: () {
                      ref.read(rideViewModelProvider.notifier).resetRideFlow();
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        AppRoutes.home,
                        (_) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

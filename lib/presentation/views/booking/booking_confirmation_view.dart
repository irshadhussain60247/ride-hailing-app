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
import '../../widgets/app_widgets/app_text_field.dart';
import '../../widgets/booking/route_summary_card.dart';

/// Booking confirmation screen with route summary, promo code, payment selector, and idempotent Book CTA.
class BookingConfirmationView extends ConsumerStatefulWidget {
  const BookingConfirmationView({super.key});

  @override
  ConsumerState<BookingConfirmationView> createState() =>
      _BookingConfirmationViewState();
}

class _BookingConfirmationViewState
    extends ConsumerState<BookingConfirmationView> {
  final _promoController = TextEditingController();

  static const _paymentMethods = [
    'Visa •••• 4242',
    'Apple Pay',
    'Cash',
  ];

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(rideViewModelProvider);
    final category = state.selectedCategory;
    final estimate = state.fareEstimate;

    if (category == null || state.destination == null || estimate == null) {
      return AppBackground(
        appBar: AppBar(title: const Text('Confirm Booking')),
        child: const Center(child: Text('Missing booking details.')),
      );
    }

    final finalEstimatedFare =
        (category.estimatedFare - state.promoDiscount).clamp(1.0, 9999.0);

    return AppBackground(
      appBar: AppBar(title: const Text('Confirm Your Ride')),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RouteSummaryCard(
                  pickup: state.pickup,
                  destination: state.destination!,
                ),
                AppSizes.gapMd,
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            category.name,
                            style: AppTypography.heading(context),
                          ),
                          Text(
                            Formatters.currency(finalEstimatedFare),
                            style: AppTypography.heading(context).copyWith(
                              color: AppColors.primaryAccent,
                            ),
                          ),
                        ],
                      ),
                      AppSizes.gapSm,
                      Text(
                        'Pickup ETA: ${Formatters.etaMinutes(category.etaMinutes)} • Trip: ${Formatters.distanceKm(estimate.distanceKm)} (${Formatters.etaMinutes(estimate.durationMinutes)})',
                        style: AppTypography.desc(context),
                      ),
                      const Divider(height: 24),
                      AppInfoRow(
                        label: 'Base Fare',
                        value: Formatters.currency(category.baseFare),
                      ),
                      AppSizes.gapXs,
                      AppInfoRow(
                        label:
                            'Distance (${Formatters.distanceKm(estimate.distanceKm)})',
                        value: Formatters.currency(
                          estimate.distanceKm * category.perKmRate,
                        ),
                      ),
                      AppSizes.gapXs,
                      AppInfoRow(
                        label:
                            'Time (${Formatters.etaMinutes(estimate.durationMinutes)})',
                        value: Formatters.currency(
                          estimate.durationMinutes * category.perMinRate,
                        ),
                      ),
                      if (state.promoDiscount > 0) ...[
                        AppSizes.gapXs,
                        AppInfoRow(
                          label: 'Promo (${state.promoCode})',
                          value: '-${Formatters.currency(state.promoDiscount)}',
                        ),
                      ],
                    ],
                  ),
                ),
                AppSizes.gapMd,
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Promo Code', style: AppTypography.subtitle(context)),
                      AppSizes.gapSm,
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: _promoController,
                              hintText: 'Try WELCOME20',
                              prefixIcon: Icons.local_offer_outlined,
                            ),
                          ),
                          AppSizes.gapSm,
                          FilledButton(
                            onPressed: () {
                              if (state.promoCode != null) {
                                ref
                                    .read(rideViewModelProvider.notifier)
                                    .clearPromoCode();
                                _promoController.clear();
                              } else {
                                ref
                                    .read(rideViewModelProvider.notifier)
                                    .applyPromoCode(_promoController.text);
                              }
                            },
                            child: Text(
                              state.promoCode != null ? 'Remove' : 'Apply',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                AppSizes.gapMd,
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Payment Method',
                        style: AppTypography.subtitle(context),
                      ),
                      AppSizes.gapSm,
                      RadioGroup<String>(
                        groupValue: state.paymentMethod,
                        onChanged: (val) {
                          if (val != null) {
                            ref
                                .read(rideViewModelProvider.notifier)
                                .setPaymentMethod(val);
                          }
                        },
                        child: Column(
                          children: _paymentMethods
                              .map(
                                (method) => RadioListTile<String>(
                                  contentPadding: EdgeInsets.zero,
                                  dense: true,
                                  value: method,
                                  title: Text(method),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                if (state.errorMessage != null) ...[
                  AppSizes.gapMd,
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSizes.md),
                    decoration: BoxDecoration(
                      color: AppColors.errorSoft,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppColors.error,
                        ),
                        AppSizes.gapSm,
                        Expanded(
                          child: Text(
                            state.errorMessage!,
                            style: const TextStyle(
                              color: AppColors.error,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                AppSizes.gapXl,
                AppButton(
                  label: state.errorMessage != null
                      ? 'Retry Booking'
                      : 'Confirm & Request ${category.name}',
                  isLoading: state.isBooking,
                  icon: Icons.check_circle_outline_rounded,
                  onPressed: () async {
                    final success = await ref
                        .read(rideViewModelProvider.notifier)
                        .bookRide();
                    if (success && context.mounted) {
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        AppRoutes.searchingDriver,
                        (route) => route.settings.name == AppRoutes.home,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

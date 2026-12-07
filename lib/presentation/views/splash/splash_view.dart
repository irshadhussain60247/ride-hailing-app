import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/ride_entity.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ride_provider.dart';
import '../../widgets/app_widgets/app_background.dart';

/// Animated splash screen that initializes auth session and recovers any active ride.
class SplashView extends ConsumerStatefulWidget {
  const SplashView({super.key});

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _bootstrap();
    });
  }

  Future<void> _bootstrap() async {
    await Future.wait([
      ref.read(authViewModelProvider.notifier).initializeSession(),
      Future<void>.delayed(AppConstants.splashDelay),
    ]);

    if (!mounted) return;

    final restoredRide =
        await ref.read(rideViewModelProvider.notifier).restoreActiveRideIfAny();

    if (!mounted) return;

    if (restoredRide != null && !restoredRide.status.isTerminal) {
      final targetRoute = switch (restoredRide.status) {
        RideStatus.requested || RideStatus.searching => AppRoutes.searchingDriver,
        RideStatus.driverAssigned => AppRoutes.driverAssigned,
        RideStatus.driverArriving ||
        RideStatus.driverWaiting ||
        RideStatus.inProgress =>
          AppRoutes.liveTracking,
        RideStatus.completed => AppRoutes.rideSummary,
        _ => AppRoutes.home,
      };
      Navigator.of(context).pushReplacementNamed(targetRoute);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: FadeTransition(
        opacity: _fadeAnim,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryAccent.withValues(alpha: 0.28),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: SvgPicture.asset(
                  'assets/icons/brand_logo.svg',
                  width: 88,
                  height: 88,
                ),
              ),
              AppSizes.gapLg,
              Text(
                AppConstants.appName,
                style: AppTypography.title(context).copyWith(fontSize: 30),
              ),
              AppSizes.gapXs,
              Text(
                AppConstants.appTagline,
                style: AppTypography.desc(context),
              ),
              AppSizes.gapXl,
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

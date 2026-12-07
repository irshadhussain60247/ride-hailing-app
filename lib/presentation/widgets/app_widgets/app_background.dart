import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/colors/app_colors.dart';

/// Scaffold wrapper with Stack, subtle AppColors.appBackground tint, and SVG pattern.
class AppBackground extends StatelessWidget {
  final Widget child;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool showSvgPattern;

  const AppBackground({
    super.key,
    required this.child,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.showSvgPattern = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            color: isDark
                ? AppColors.scaffoldDark
                : AppColors.appBackground.withValues(alpha: 0.14),
          ),
          if (showSvgPattern)
            Positioned.fill(
              child: IgnorePointer(
                child: SvgPicture.asset(
                  'assets/bg/background.svg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/location_entity.dart';
import '../app_widgets/app_card.dart';

/// Displays pickup and destination locations connected by a route indicator.
class RouteSummaryCard extends StatelessWidget {
  final LocationEntity pickup;
  final LocationEntity destination;

  const RouteSummaryCard({
    super.key,
    required this.pickup,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Trip Route', style: AppTypography.subtitle(context)),
          AppSizes.gapMd,
          RoutePointRow(
            svgAsset: 'assets/icons/pickup_pin.svg',
            title: pickup.name,
            subtitle: pickup.address,
          ),
          const Padding(
            padding: EdgeInsets.only(left: 13, top: 4, bottom: 4),
            child: SizedBox(
              height: 18,
              child: VerticalDivider(width: 2),
            ),
          ),
          RoutePointRow(
            svgAsset: 'assets/icons/destination_pin.svg',
            title: destination.name,
            subtitle: destination.address,
          ),
        ],
      ),
    );
  }
}

/// Single location row with SVG pin icon, title, and street address.
class RoutePointRow extends StatelessWidget {
  final String svgAsset;
  final String title;
  final String subtitle;

  const RoutePointRow({
    super.key,
    required this.svgAsset,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SvgPicture.asset(svgAsset, width: 26, height: 26),
        AppSizes.gapMd,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.subtitle(context)),
              Text(subtitle, style: AppTypography.subdesc(context)),
            ],
          ),
        ),
      ],
    );
  }
}

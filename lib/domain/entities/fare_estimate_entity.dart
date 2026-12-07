import 'package:equatable/equatable.dart';
import 'ride_category_entity.dart';

/// Result of a fare & ETA estimation request.
class FareEstimateEntity extends Equatable {
  final double distanceKm;
  final int durationMinutes;
  final List<RideCategoryEntity> categories;

  const FareEstimateEntity({
    required this.distanceKm,
    required this.durationMinutes,
    required this.categories,
  });

  @override
  List<Object?> get props => [distanceKm, durationMinutes, categories];
}

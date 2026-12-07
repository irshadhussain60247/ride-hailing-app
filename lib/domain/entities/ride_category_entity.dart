import 'package:equatable/equatable.dart';

enum RideCategoryType { economy, comfort, xl, premium }

/// Immutable ride category with pricing breakdown and ETA.
class RideCategoryEntity extends Equatable {
  final RideCategoryType type;
  final String name;
  final String description;
  final int seatCapacity;
  final double baseFare;
  final double perKmRate;
  final double perMinRate;
  final double surgeMultiplier;
  final int etaMinutes;
  final double estimatedFare;
  final String? badge;

  const RideCategoryEntity({
    required this.type,
    required this.name,
    required this.description,
    required this.seatCapacity,
    required this.baseFare,
    required this.perKmRate,
    required this.perMinRate,
    this.surgeMultiplier = 1.0,
    required this.etaMinutes,
    required this.estimatedFare,
    this.badge,
  });

  RideCategoryEntity copyWith({
    int? etaMinutes,
    double? estimatedFare,
    double? surgeMultiplier,
  }) {
    return RideCategoryEntity(
      type: type,
      name: name,
      description: description,
      seatCapacity: seatCapacity,
      baseFare: baseFare,
      perKmRate: perKmRate,
      perMinRate: perMinRate,
      surgeMultiplier: surgeMultiplier ?? this.surgeMultiplier,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      estimatedFare: estimatedFare ?? this.estimatedFare,
      badge: badge,
    );
  }

  @override
  List<Object?> get props => [
        type,
        name,
        description,
        seatCapacity,
        baseFare,
        perKmRate,
        perMinRate,
        surgeMultiplier,
        etaMinutes,
        estimatedFare,
        badge,
      ];
}

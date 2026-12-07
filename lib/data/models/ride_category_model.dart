class RideCategoryModel {
  final String type;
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

  const RideCategoryModel({
    required this.type,
    required this.name,
    required this.description,
    required this.seatCapacity,
    required this.baseFare,
    required this.perKmRate,
    required this.perMinRate,
    required this.surgeMultiplier,
    required this.etaMinutes,
    required this.estimatedFare,
    this.badge,
  });

  factory RideCategoryModel.fromJson(Map<String, dynamic> json) {
    return RideCategoryModel(
      type: json['type'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      seatCapacity: (json['seat_capacity'] as num).toInt(),
      baseFare: (json['base_fare'] as num).toDouble(),
      perKmRate: (json['per_km_rate'] as num).toDouble(),
      perMinRate: (json['per_min_rate'] as num).toDouble(),
      surgeMultiplier: (json['surge_multiplier'] as num?)?.toDouble() ?? 1.0,
      etaMinutes: (json['eta_minutes'] as num).toInt(),
      estimatedFare: (json['estimated_fare'] as num).toDouble(),
      badge: json['badge'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'name': name,
        'description': description,
        'seat_capacity': seatCapacity,
        'base_fare': baseFare,
        'per_km_rate': perKmRate,
        'per_min_rate': perMinRate,
        'surge_multiplier': surgeMultiplier,
        'eta_minutes': etaMinutes,
        'estimated_fare': estimatedFare,
        'badge': badge,
      };
}

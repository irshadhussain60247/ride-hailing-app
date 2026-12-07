import 'driver_model.dart';
import 'location_model.dart';
import 'ride_category_model.dart';

class RideModel {
  final String id;
  final String idempotencyKey;
  final LocationModel pickup;
  final LocationModel destination;
  final RideCategoryModel category;
  final String status;
  final double distanceKm;
  final int estimatedDurationMinutes;
  final double estimatedFare;
  final double? finalFare;
  final DriverModel? driver;
  final String createdAt;
  final String? startedAt;
  final String? completedAt;
  final String paymentMethod;

  const RideModel({
    required this.id,
    required this.idempotencyKey,
    required this.pickup,
    required this.destination,
    required this.category,
    required this.status,
    required this.distanceKm,
    required this.estimatedDurationMinutes,
    required this.estimatedFare,
    this.finalFare,
    this.driver,
    required this.createdAt,
    this.startedAt,
    this.completedAt,
    required this.paymentMethod,
  });

  factory RideModel.fromJson(Map<String, dynamic> json) {
    return RideModel(
      id: json['id'] as String,
      idempotencyKey: json['idempotency_key'] as String,
      pickup: LocationModel.fromJson(json['pickup'] as Map<String, dynamic>),
      destination:
          LocationModel.fromJson(json['destination'] as Map<String, dynamic>),
      category:
          RideCategoryModel.fromJson(json['category'] as Map<String, dynamic>),
      status: json['status'] as String,
      distanceKm: (json['distance_km'] as num).toDouble(),
      estimatedDurationMinutes:
          (json['estimated_duration_minutes'] as num).toInt(),
      estimatedFare: (json['estimated_fare'] as num).toDouble(),
      finalFare: (json['final_fare'] as num?)?.toDouble(),
      driver: json['driver'] != null
          ? DriverModel.fromJson(json['driver'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] as String,
      startedAt: json['started_at'] as String?,
      completedAt: json['completed_at'] as String?,
      paymentMethod: json['payment_method'] as String? ?? 'Visa •••• 4242',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'idempotency_key': idempotencyKey,
        'pickup': pickup.toJson(),
        'destination': destination.toJson(),
        'category': category.toJson(),
        'status': status,
        'distance_km': distanceKm,
        'estimated_duration_minutes': estimatedDurationMinutes,
        'estimated_fare': estimatedFare,
        'final_fare': finalFare,
        'driver': driver?.toJson(),
        'created_at': createdAt,
        'started_at': startedAt,
        'completed_at': completedAt,
        'payment_method': paymentMethod,
      };
}

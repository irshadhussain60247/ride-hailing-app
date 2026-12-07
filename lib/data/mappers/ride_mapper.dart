import '../../domain/entities/driver_entity.dart';
import '../../domain/entities/fare_estimate_entity.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/entities/ride_category_entity.dart';
import '../../domain/entities/ride_entity.dart';
import '../models/driver_model.dart';
import '../models/fare_estimate_model.dart';
import '../models/location_model.dart';
import '../models/ride_category_model.dart';
import '../models/ride_model.dart';

extension LocationModelMapper on LocationModel {
  LocationEntity toEntity() => LocationEntity(
        id: id,
        name: name,
        address: address,
        latitude: latitude,
        longitude: longitude,
      );
}

extension LocationEntityMapper on LocationEntity {
  LocationModel toModel() => LocationModel(
        id: id,
        name: name,
        address: address,
        latitude: latitude,
        longitude: longitude,
      );
}

extension RideCategoryModelMapper on RideCategoryModel {
  RideCategoryEntity toEntity() => RideCategoryEntity(
        type: RideCategoryType.values.firstWhere(
          (e) => e.name == type,
          orElse: () => RideCategoryType.economy,
        ),
        name: name,
        description: description,
        seatCapacity: seatCapacity,
        baseFare: baseFare,
        perKmRate: perKmRate,
        perMinRate: perMinRate,
        surgeMultiplier: surgeMultiplier,
        etaMinutes: etaMinutes,
        estimatedFare: estimatedFare,
        badge: badge,
      );
}

extension RideCategoryEntityMapper on RideCategoryEntity {
  RideCategoryModel toModel() => RideCategoryModel(
        type: type.name,
        name: name,
        description: description,
        seatCapacity: seatCapacity,
        baseFare: baseFare,
        perKmRate: perKmRate,
        perMinRate: perMinRate,
        surgeMultiplier: surgeMultiplier,
        etaMinutes: etaMinutes,
        estimatedFare: estimatedFare,
        badge: badge,
      );
}

extension DriverModelMapper on DriverModel {
  DriverEntity toEntity() => DriverEntity(
        id: id,
        name: name,
        rating: rating,
        totalTrips: totalTrips,
        vehicleModel: vehicleModel,
        vehicleColor: vehicleColor,
        licensePlate: licensePlate,
        latitude: latitude,
        longitude: longitude,
        heading: heading,
        etaMinutes: etaMinutes,
        phoneNumber: phoneNumber,
      );
}

extension DriverEntityMapper on DriverEntity {
  DriverModel toModel() => DriverModel(
        id: id,
        name: name,
        rating: rating,
        totalTrips: totalTrips,
        vehicleModel: vehicleModel,
        vehicleColor: vehicleColor,
        licensePlate: licensePlate,
        latitude: latitude,
        longitude: longitude,
        heading: heading,
        etaMinutes: etaMinutes,
        phoneNumber: phoneNumber,
      );
}

extension FareEstimateModelMapper on FareEstimateModel {
  FareEstimateEntity toEntity() => FareEstimateEntity(
        distanceKm: distanceKm,
        durationMinutes: durationMinutes,
        categories: categories.map((e) => e.toEntity()).toList(),
      );
}

extension RideModelMapper on RideModel {
  RideEntity toEntity() => RideEntity(
        id: id,
        idempotencyKey: idempotencyKey,
        pickup: pickup.toEntity(),
        destination: destination.toEntity(),
        category: category.toEntity(),
        status: RideStatus.values.firstWhere(
          (e) => e.name == status,
          orElse: () => RideStatus.requested,
        ),
        distanceKm: distanceKm,
        estimatedDurationMinutes: estimatedDurationMinutes,
        estimatedFare: estimatedFare,
        finalFare: finalFare,
        driver: driver?.toEntity(),
        createdAt: DateTime.parse(createdAt),
        startedAt: startedAt != null ? DateTime.tryParse(startedAt!) : null,
        completedAt:
            completedAt != null ? DateTime.tryParse(completedAt!) : null,
        paymentMethod: paymentMethod,
      );
}

extension RideEntityMapper on RideEntity {
  RideModel toModel() => RideModel(
        id: id,
        idempotencyKey: idempotencyKey,
        pickup: pickup.toModel(),
        destination: destination.toModel(),
        category: category.toModel(),
        status: status.name,
        distanceKm: distanceKm,
        estimatedDurationMinutes: estimatedDurationMinutes,
        estimatedFare: estimatedFare,
        finalFare: finalFare,
        driver: driver?.toModel(),
        createdAt: createdAt.toIso8601String(),
        startedAt: startedAt?.toIso8601String(),
        completedAt: completedAt?.toIso8601String(),
        paymentMethod: paymentMethod,
      );
}

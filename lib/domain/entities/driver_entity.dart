import 'package:equatable/equatable.dart';

/// Immutable driver entity representing an online or assigned driver.
class DriverEntity extends Equatable {
  final String id;
  final String name;
  final double rating;
  final int totalTrips;
  final String vehicleModel;
  final String vehicleColor;
  final String licensePlate;
  final double latitude;
  final double longitude;
  final double heading;
  final int etaMinutes;
  final String phoneNumber;

  const DriverEntity({
    required this.id,
    required this.name,
    required this.rating,
    required this.totalTrips,
    required this.vehicleModel,
    required this.vehicleColor,
    required this.licensePlate,
    required this.latitude,
    required this.longitude,
    this.heading = 0,
    required this.etaMinutes,
    required this.phoneNumber,
  });

  DriverEntity copyWith({
    double? latitude,
    double? longitude,
    double? heading,
    int? etaMinutes,
  }) {
    return DriverEntity(
      id: id,
      name: name,
      rating: rating,
      totalTrips: totalTrips,
      vehicleModel: vehicleModel,
      vehicleColor: vehicleColor,
      licensePlate: licensePlate,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      heading: heading ?? this.heading,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      phoneNumber: phoneNumber,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        rating,
        totalTrips,
        vehicleModel,
        vehicleColor,
        licensePlate,
        latitude,
        longitude,
        heading,
        etaMinutes,
        phoneNumber,
      ];
}

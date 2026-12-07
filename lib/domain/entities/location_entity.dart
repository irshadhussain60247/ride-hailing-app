import 'package:equatable/equatable.dart';

/// Immutable geographic location used for pickup, destination, and search results.
class LocationEntity extends Equatable {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  const LocationEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [id, name, address, latitude, longitude];
}

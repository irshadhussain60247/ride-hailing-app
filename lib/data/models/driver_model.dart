class DriverModel {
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

  const DriverModel({
    required this.id,
    required this.name,
    required this.rating,
    required this.totalTrips,
    required this.vehicleModel,
    required this.vehicleColor,
    required this.licensePlate,
    required this.latitude,
    required this.longitude,
    required this.heading,
    required this.etaMinutes,
    required this.phoneNumber,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      id: json['id'] as String,
      name: json['name'] as String,
      rating: (json['rating'] as num).toDouble(),
      totalTrips: (json['total_trips'] as num).toInt(),
      vehicleModel: json['vehicle_model'] as String,
      vehicleColor: json['vehicle_color'] as String,
      licensePlate: json['license_plate'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      heading: (json['heading'] as num?)?.toDouble() ?? 0.0,
      etaMinutes: (json['eta_minutes'] as num).toInt(),
      phoneNumber: json['phone_number'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'rating': rating,
        'total_trips': totalTrips,
        'vehicle_model': vehicleModel,
        'vehicle_color': vehicleColor,
        'license_plate': licensePlate,
        'latitude': latitude,
        'longitude': longitude,
        'heading': heading,
        'eta_minutes': etaMinutes,
        'phone_number': phoneNumber,
      };
}

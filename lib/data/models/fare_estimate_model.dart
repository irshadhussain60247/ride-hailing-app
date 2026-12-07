import 'ride_category_model.dart';

class FareEstimateModel {
  final double distanceKm;
  final int durationMinutes;
  final List<RideCategoryModel> categories;

  const FareEstimateModel({
    required this.distanceKm,
    required this.durationMinutes,
    required this.categories,
  });

  factory FareEstimateModel.fromJson(Map<String, dynamic> json) {
    final rawCategories = json['categories'] as List<dynamic>;
    return FareEstimateModel(
      distanceKm: (json['distance_km'] as num).toDouble(),
      durationMinutes: (json['duration_minutes'] as num).toInt(),
      categories: rawCategories
          .map((e) => RideCategoryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

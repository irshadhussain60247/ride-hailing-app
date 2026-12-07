import 'package:dio/dio.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/network/dio_client.dart';
import '../../models/driver_model.dart';
import '../../models/fare_estimate_model.dart';
import '../../models/location_model.dart';
import '../../models/ride_category_model.dart';
import '../../models/ride_model.dart';

class RideRemoteDataSource {
  final DioClient _client;

  RideRemoteDataSource(this._client);

  Future<FareEstimateModel> estimateFares({
    required LocationModel pickup,
    required LocationModel destination,
  }) async {
    final response = await _client.post(
      ApiEndpoints.estimateFare,
      data: {
        'pickup': pickup.toJson(),
        'destination': destination.toJson(),
      },
    );

    final data = response.data;
    if (data is! Map<String, dynamic> ||
        data['categories'] is! List ||
        data['distance_km'] == null) {
      throw const UnexpectedResponseException(
        'Unexpected fare estimate response format.',
      );
    }

    try {
      return FareEstimateModel.fromJson(data);
    } catch (_) {
      throw const UnexpectedResponseException(
        'Failed to parse fare estimate response.',
      );
    }
  }

  Future<RideModel> createRide({
    required LocationModel pickup,
    required LocationModel destination,
    required RideCategoryModel category,
    required String idempotencyKey,
    required String paymentMethod,
  }) async {
    final response = await _client.post(
      ApiEndpoints.createRide,
      data: {
        'pickup': pickup.toJson(),
        'destination': destination.toJson(),
        'category': category.toJson(),
        'idempotency_key': idempotencyKey,
        'payment_method': paymentMethod,
      },
      options: Options(
        headers: {'Idempotency-Key': idempotencyKey},
      ),
    );

    final data = response.data;
    if (data is! Map<String, dynamic> || data['id'] == null) {
      throw const UnexpectedResponseException(
        'Unexpected ride creation response format.',
      );
    }

    try {
      return RideModel.fromJson(data);
    } catch (_) {
      throw const UnexpectedResponseException(
        'Failed to parse created ride response.',
      );
    }
  }

  Future<RideModel> getRideDetails(String rideId) async {
    final response = await _client.get(ApiEndpoints.rideDetails(rideId));
    final data = response.data;
    if (data is! Map<String, dynamic> || data['id'] == null) {
      throw const UnexpectedResponseException(
        'Unexpected ride details response format.',
      );
    }
    try {
      return RideModel.fromJson(data);
    } catch (_) {
      throw const UnexpectedResponseException(
        'Failed to parse ride details response.',
      );
    }
  }

  Future<RideModel> cancelRide({
    required String rideId,
    String? reason,
  }) async {
    final response = await _client.post(
      ApiEndpoints.cancelRide(rideId),
      data: {
        if (reason != null) 'reason': reason,
      },
    );
    final data = response.data;
    if (data is! Map<String, dynamic> || data['id'] == null) {
      throw const UnexpectedResponseException(
        'Unexpected cancel ride response format.',
      );
    }
    try {
      return RideModel.fromJson(data);
    } catch (_) {
      throw const UnexpectedResponseException(
        'Failed to parse cancel ride response.',
      );
    }
  }

  Future<List<DriverModel>> getNearbyDrivers({
    required double latitude,
    required double longitude,
  }) async {
    final response = await _client.get(
      ApiEndpoints.nearbyDrivers,
      queryParameters: {
        'lat': latitude,
        'lng': longitude,
      },
    );
    final data = response.data;
    if (data is! Map<String, dynamic> || data['drivers'] is! List) {
      throw const UnexpectedResponseException(
        'Unexpected nearby drivers response format.',
      );
    }

    try {
      return (data['drivers'] as List<dynamic>)
          .map((e) => DriverModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw const UnexpectedResponseException(
        'Failed to parse nearby drivers list.',
      );
    }
  }
}

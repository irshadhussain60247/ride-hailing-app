import 'dart:math' as math;
import 'package:dio/dio.dart';
import '../../../core/constants/api_endpoints.dart';

/// Stateful in-memory mock backend wired as a Dio Interceptor.
/// Allows Dio's full pipeline (interceptors, auth headers, retries, timeouts)
/// to execute end-to-end without requiring a live server.
class MockBackendInterceptor extends Interceptor {
  final Map<String, Map<String, dynamic>> _ridesById = {};
  final Map<String, String> _idempotencyToRideId = {};

  /// Simulation flags for testing & demonstrating reliability edge cases (Task E).
  bool simulateOffline = false;
  bool simulateUnexpectedResponse = false;
  bool simulateServerTimeout = false;

  /// Optional artificial latency for realistic UX.
  final Duration simulatedLatency;

  MockBackendInterceptor({
    this.simulatedLatency = const Duration(milliseconds: 350),
  });

  /// Allows the WebSocket simulator to keep the backend ride state in sync.
  void updateRideStatusInStore(
    String rideId,
    String status, {
    Map<String, dynamic>? driverJson,
    double? finalFare,
  }) {
    final existing = _ridesById[rideId];
    if (existing == null) return;
    existing['status'] = status;
    if (driverJson != null) {
      existing['driver'] = driverJson;
    }
    if (status == 'inProgress' && existing['started_at'] == null) {
      existing['started_at'] = DateTime.now().toIso8601String();
    }
    if (status == 'completed') {
      existing['completed_at'] = DateTime.now().toIso8601String();
      existing['final_fare'] = finalFare ?? existing['estimated_fare'];
    }
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }

    if (simulateOffline) {
      return handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          message: 'No internet connection (simulated)',
        ),
      );
    }

    if (simulateServerTimeout) {
      return handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.receiveTimeout,
          message: 'Receive timeout (simulated)',
        ),
      );
    }

    if (simulateUnexpectedResponse) {
      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {'unexpected_schema': true, 'payload': 'corrupted'},
        ),
      );
    }

    final path = options.path;
    final method = options.method.toUpperCase();

    // 1. GET /api/auth/me
    if (method == 'GET' && path == ApiEndpoints.currentUser) {
      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'id': 'usr_rider_01',
            'name': 'Alex Morgan',
            'email': 'alex.morgan@rideflow.app',
            'phone': '+1 (555) 234-8910',
            'rating': 4.94,
          },
        ),
      );
    }

    // 2. POST /api/rides/estimate
    if (method == 'POST' && path == ApiEndpoints.estimateFare) {
      final body = options.data as Map<String, dynamic>? ?? {};
      final pickup = body['pickup'] as Map<String, dynamic>?;
      final destination = body['destination'] as Map<String, dynamic>?;

      if (pickup == null || destination == null) {
        return handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: options,
              statusCode: 400,
              data: {'message': 'Pickup and destination are required.'},
            ),
          ),
        );
      }

      final lat1 = (pickup['latitude'] as num).toDouble();
      final lon1 = (pickup['longitude'] as num).toDouble();
      final lat2 = (destination['latitude'] as num).toDouble();
      final lon2 = (destination['longitude'] as num).toDouble();

      final distanceKm = math.max(1.2, _haversineKm(lat1, lon1, lat2, lon2));
      final durationMinutes = math.max(4, (distanceKm * 2.6).round());

      final categories = [
        _buildCategory(
          type: 'economy',
          name: 'RideX',
          description: 'Affordable everyday rides',
          seats: 4,
          base: 3.00,
          perKm: 1.35,
          perMin: 0.25,
          surge: 1.0,
          eta: 3,
          distanceKm: distanceKm,
          durationMin: durationMinutes,
          badge: 'Best Value',
        ),
        _buildCategory(
          type: 'comfort',
          name: 'Comfort',
          description: 'Newer cars with extra legroom',
          seats: 4,
          base: 4.50,
          perKm: 1.75,
          perMin: 0.35,
          surge: 1.0,
          eta: 4,
          distanceKm: distanceKm,
          durationMin: durationMinutes,
        ),
        _buildCategory(
          type: 'xl',
          name: 'RideXL',
          description: 'Spacious SUVs for up to 6',
          seats: 6,
          base: 6.00,
          perKm: 2.20,
          perMin: 0.45,
          surge: 1.0,
          eta: 6,
          distanceKm: distanceKm,
          durationMin: durationMinutes,
        ),
        _buildCategory(
          type: 'premium',
          name: 'Black',
          description: 'Luxury sedans with top-rated drivers',
          seats: 4,
          base: 8.50,
          perKm: 2.95,
          perMin: 0.60,
          surge: 1.0,
          eta: 5,
          distanceKm: distanceKm,
          durationMin: durationMinutes,
          badge: 'VIP',
        ),
      ];

      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'distance_km': double.parse(distanceKm.toStringAsFixed(2)),
            'duration_minutes': durationMinutes,
            'categories': categories,
          },
        ),
      );
    }

    // 3. POST /api/rides
    if (method == 'POST' && path == ApiEndpoints.createRide) {
      final body = options.data as Map<String, dynamic>? ?? {};
      final idempotencyKey =
          (options.headers['Idempotency-Key'] as String?) ??
              (body['idempotency_key'] as String? ?? '');

      // Idempotency guard: prevent duplicate ride creation on double-tap or retry.
      if (idempotencyKey.isNotEmpty &&
          _idempotencyToRideId.containsKey(idempotencyKey)) {
        final existingId = _idempotencyToRideId[idempotencyKey]!;
        final existingRide = _ridesById[existingId];
        if (existingRide != null) {
          return handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: Map<String, dynamic>.from(existingRide),
            ),
          );
        }
      }

      final rideId = 'ride_${DateTime.now().millisecondsSinceEpoch}';
      final category = body['category'] as Map<String, dynamic>;
      final rideJson = <String, dynamic>{
        'id': rideId,
        'idempotency_key': idempotencyKey,
        'pickup': body['pickup'],
        'destination': body['destination'],
        'category': category,
        'status': 'requested',
        'distance_km': body['distance_km'] ?? 5.4,
        'estimated_duration_minutes': body['estimated_duration_minutes'] ?? 14,
        'estimated_fare': category['estimated_fare'],
        'final_fare': null,
        'driver': null,
        'created_at': DateTime.now().toIso8601String(),
        'started_at': null,
        'completed_at': null,
        'payment_method': body['payment_method'] ?? 'Visa •••• 4242',
      };

      _ridesById[rideId] = rideJson;
      if (idempotencyKey.isNotEmpty) {
        _idempotencyToRideId[idempotencyKey] = rideId;
      }

      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 201,
          data: Map<String, dynamic>.from(rideJson),
        ),
      );
    }

    // 4. POST /api/rides/{id}/cancel
    if (method == 'POST' &&
        path.startsWith('/api/rides/') &&
        path.endsWith('/cancel')) {
      final segments = path.split('/');
      final rideId = segments.length >= 4 ? segments[3] : '';
      final ride = _ridesById[rideId];

      if (ride == null) {
        return handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: options,
              statusCode: 404,
              data: {'message': 'Ride not found.'},
            ),
          ),
        );
      }

      final status = ride['status'] as String;
      if (status == 'completed') {
        return handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: options,
              statusCode: 409,
              data: {
                'message': 'Cannot cancel a ride that has already completed.',
              },
            ),
          ),
        );
      }

      ride['status'] = 'cancelledByRider';
      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: Map<String, dynamic>.from(ride),
        ),
      );
    }

    // 5. GET /api/rides/{id}
    if (method == 'GET' && path.startsWith('/api/rides/')) {
      final rideId = path.replaceFirst('/api/rides/', '');
      final ride = _ridesById[rideId];
      if (ride == null) {
        return handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: options,
              statusCode: 404,
              data: {'message': 'Ride not found.'},
            ),
          ),
        );
      }
      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: Map<String, dynamic>.from(ride),
        ),
      );
    }

    // 6. GET /api/drivers/nearby
    if (method == 'GET' && path == ApiEndpoints.nearbyDrivers) {
      final lat =
          double.tryParse('${options.queryParameters['lat']}') ?? 37.7749;
      final lng =
          double.tryParse('${options.queryParameters['lng']}') ?? -122.4194;

      final drivers = [
        {
          'id': 'drv_01',
          'name': 'Marcus Vance',
          'rating': 4.95,
          'total_trips': 1842,
          'vehicle_model': 'Toyota Camry Hybrid',
          'vehicle_color': 'Midnight Silver',
          'license_plate': '7XRF-902',
          'latitude': lat + 0.0032,
          'longitude': lng - 0.0021,
          'heading': 45.0,
          'eta_minutes': 3,
          'phone_number': '+1 (555) 890-1122',
        },
        {
          'id': 'drv_02',
          'name': 'Elena Rostova',
          'rating': 4.98,
          'total_trips': 2410,
          'vehicle_model': 'Tesla Model 3',
          'vehicle_color': 'Pearl White',
          'license_plate': 'EV-8841',
          'latitude': lat - 0.0025,
          'longitude': lng + 0.0034,
          'heading': 120.0,
          'eta_minutes': 4,
          'phone_number': '+1 (555) 774-3310',
        },
        {
          'id': 'drv_03',
          'name': 'Tariq Al-Mansoor',
          'rating': 4.91,
          'total_trips': 965,
          'vehicle_model': 'Honda Accord',
          'vehicle_color': 'Obsidian Black',
          'license_plate': '9KLP-210',
          'latitude': lat + 0.0048,
          'longitude': lng + 0.0018,
          'heading': 210.0,
          'eta_minutes': 5,
          'phone_number': '+1 (555) 612-9045',
        },
        {
          'id': 'drv_04',
          'name': 'Sofia Chen',
          'rating': 4.97,
          'total_trips': 3120,
          'vehicle_model': 'Lexus ES 350',
          'vehicle_color': 'Graphite',
          'license_plate': 'VIP-409',
          'latitude': lat - 0.0041,
          'longitude': lng - 0.0029,
          'heading': 310.0,
          'eta_minutes': 6,
          'phone_number': '+1 (555) 391-5501',
        },
      ];

      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {'drivers': drivers},
        ),
      );
    }

    handler.next(options);
  }

  Map<String, dynamic> _buildCategory({
    required String type,
    required String name,
    required String description,
    required int seats,
    required double base,
    required double perKm,
    required double perMin,
    required double surge,
    required int eta,
    required double distanceKm,
    required int durationMin,
    String? badge,
  }) {
    final rawFare = (base + (distanceKm * perKm) + (durationMin * perMin)) * surge;
    return {
      'type': type,
      'name': name,
      'description': description,
      'seat_capacity': seats,
      'base_fare': base,
      'per_km_rate': perKm,
      'per_min_rate': perMin,
      'surge_multiplier': surge,
      'eta_minutes': eta,
      'estimated_fare': double.parse(rawFare.toStringAsFixed(2)),
      if (badge != null) 'badge': badge,
    };
  }

  double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(lat1)) *
            math.cos(_degToRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  double _degToRad(double deg) => deg * (math.pi / 180.0);
}

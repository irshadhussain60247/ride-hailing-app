import '../../core/errors/failures.dart';
import '../../core/network/realtime_socket_service.dart';
import '../entities/driver_entity.dart';
import '../entities/fare_estimate_entity.dart';
import '../entities/location_entity.dart';
import '../entities/ride_category_entity.dart';
import '../entities/ride_entity.dart';

/// Repository contract for ride booking, fare estimation, drivers, and real-time updates.
abstract class RideRepository {
  Future<Result<FareEstimateEntity>> estimateFares({
    required LocationEntity pickup,
    required LocationEntity destination,
  });

  Future<Result<RideEntity>> createRide({
    required LocationEntity pickup,
    required LocationEntity destination,
    required RideCategoryEntity category,
    required String idempotencyKey,
    required String paymentMethod,
  });

  Future<Result<RideEntity>> getRideDetails(String rideId);

  Future<Result<RideEntity>> cancelRide({
    required String rideId,
    String? reason,
  });

  Future<Result<List<DriverEntity>>> getNearbyDrivers({
    required double latitude,
    required double longitude,
  });

  // Real-time WebSocket stream & controls
  Stream<RideSocketEvent> watchRideEvents();
  Stream<SocketConnectionState> watchConnectionState();
  Future<void> connectToRideUpdates(String rideId, {double? baseFare});
  Future<void> acceptDriverOffer(String rideId, DriverEntity driver);
  Future<void> confirmPickupAndStartRide(String rideId);
  Future<void> disconnectFromRideUpdates();
  void simulateDriverCancel(String rideId);
  void simulateLocationDropout(bool drop);

  // Local snapshot & trip history persistence
  Future<void> saveActiveRideSnapshot(RideEntity ride);
  Future<RideEntity?> getActiveRideSnapshot();
  Future<void> clearActiveRideSnapshot();
  Future<void> saveRideToHistory(RideEntity ride);
  Future<List<RideEntity>> getRideHistory();
}

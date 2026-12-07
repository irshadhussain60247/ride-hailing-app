import '../../../core/errors/exceptions.dart';
import '../../../core/errors/failures.dart';
import '../../../core/network/realtime_socket_service.dart';
import '../../../domain/entities/driver_entity.dart';
import '../../../domain/entities/fare_estimate_entity.dart';
import '../../../domain/entities/location_entity.dart';
import '../../../domain/entities/ride_category_entity.dart';
import '../../../domain/entities/ride_entity.dart';
import '../../../domain/repositories/ride_repository.dart';
import '../datasources/local/ride_local_data_source.dart';
import '../datasources/remote/ride_remote_data_source.dart';
import '../mappers/ride_mapper.dart';

class RideRepositoryImpl implements RideRepository {
  final RideRemoteDataSource _remote;
  final RideLocalDataSource _local;
  final RealtimeSocketService _socket;

  RideRepositoryImpl({
    required RideRemoteDataSource remote,
    required RideLocalDataSource local,
    required RealtimeSocketService socket,
  })  : _remote = remote,
        _local = local,
        _socket = socket;

  @override
  Future<Result<FareEstimateEntity>> estimateFares({
    required LocationEntity pickup,
    required LocationEntity destination,
  }) async {
    try {
      final model = await _remote.estimateFares(
        pickup: pickup.toModel(),
        destination: destination.toModel(),
      );
      return Success(model.toEntity());
    } on AppException catch (e) {
      return ErrorResult(_mapException(e));
    } catch (e) {
      return ErrorResult(UnexpectedResponseFailure(e.toString()));
    }
  }

  @override
  Future<Result<RideEntity>> createRide({
    required LocationEntity pickup,
    required LocationEntity destination,
    required RideCategoryEntity category,
    required String idempotencyKey,
    required String paymentMethod,
  }) async {
    try {
      final model = await _remote.createRide(
        pickup: pickup.toModel(),
        destination: destination.toModel(),
        category: category.toModel(),
        idempotencyKey: idempotencyKey,
        paymentMethod: paymentMethod,
      );
      final entity = model.toEntity();
      await _local.saveActiveRide(model);
      return Success(entity);
    } on AppException catch (e) {
      return ErrorResult(_mapException(e));
    } catch (e) {
      return ErrorResult(UnexpectedResponseFailure(e.toString()));
    }
  }

  @override
  Future<Result<RideEntity>> getRideDetails(String rideId) async {
    try {
      final model = await _remote.getRideDetails(rideId);
      final entity = model.toEntity();
      if (!entity.status.isTerminal) {
        await _local.saveActiveRide(model);
      }
      return Success(entity);
    } on AppException catch (e) {
      return ErrorResult(_mapException(e));
    } catch (e) {
      return ErrorResult(UnexpectedResponseFailure(e.toString()));
    }
  }

  @override
  Future<Result<RideEntity>> cancelRide({
    required String rideId,
    String? reason,
  }) async {
    try {
      final model = await _remote.cancelRide(rideId: rideId, reason: reason);
      await _local.clearActiveRide();
      await _socket.disconnect();
      return Success(model.toEntity());
    } on AppException catch (e) {
      return ErrorResult(_mapException(e));
    } catch (e) {
      return ErrorResult(UnexpectedResponseFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<DriverEntity>>> getNearbyDrivers({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final models = await _remote.getNearbyDrivers(
        latitude: latitude,
        longitude: longitude,
      );
      return Success(models.map((e) => e.toEntity()).toList());
    } on AppException catch (e) {
      return ErrorResult(_mapException(e));
    } catch (e) {
      return ErrorResult(UnexpectedResponseFailure(e.toString()));
    }
  }

  @override
  Stream<RideSocketEvent> watchRideEvents() => _socket.events;

  @override
  Stream<SocketConnectionState> watchConnectionState() =>
      _socket.connectionState;

  @override
  Future<void> connectToRideUpdates(String rideId, {double? baseFare}) =>
      _socket.connect(rideId, baseFare: baseFare);

  @override
  Future<void> acceptDriverOffer(String rideId, DriverEntity driver) =>
      _socket.acceptDriverOffer(rideId, driver.toModel().toJson());

  @override
  Future<void> confirmPickupAndStartRide(String rideId) =>
      _socket.confirmPickupAndStartRide(rideId);

  @override
  Future<void> disconnectFromRideUpdates() => _socket.disconnect();

  @override
  void simulateDriverCancel(String rideId) =>
      _socket.simulateDriverCancel(rideId);

  @override
  void simulateLocationDropout(bool drop) =>
      _socket.simulateLocationDropout(drop);

  @override
  Future<void> saveActiveRideSnapshot(RideEntity ride) =>
      _local.saveActiveRide(ride.toModel());

  @override
  Future<RideEntity?> getActiveRideSnapshot() async {
    return _local.getActiveRide()?.toEntity();
  }

  @override
  Future<void> clearActiveRideSnapshot() => _local.clearActiveRide();

  @override
  Future<void> saveRideToHistory(RideEntity ride) =>
      _local.saveRideToHistory(ride.toModel());

  @override
  Future<List<RideEntity>> getRideHistory() async {
    return _local.getRideHistory().map((e) => e.toEntity()).toList();
  }

  Failure _mapException(AppException e) {
    return switch (e) {
      NetworkException() => NetworkFailure(e.message),
      TimeoutException() => TimeoutFailure(e.message),
      UnauthorizedException() => UnauthorizedFailure(e.message),
      UnexpectedResponseException() => UnexpectedResponseFailure(e.message),
      InvalidRideStateException() => InvalidStateFailure(e.message),
      CacheException() => CacheFailure(e.message),
      ServerException() => ServerFailure(e.message, code: e.statusCode),
    };
  }
}

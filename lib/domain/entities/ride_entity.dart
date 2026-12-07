import 'package:equatable/equatable.dart';
import 'driver_entity.dart';
import 'location_entity.dart';
import 'ride_category_entity.dart';

/// Strict ride lifecycle states.
enum RideStatus {
  requested,
  searching,
  driverAssigned,
  driverArriving,
  driverWaiting,
  inProgress,
  completed,
  cancelledByRider,
  cancelledByDriver,
}

extension RideStatusX on RideStatus {
  bool get isTerminal =>
      this == RideStatus.completed ||
      this == RideStatus.cancelledByRider ||
      this == RideStatus.cancelledByDriver;

  bool get isCancellable =>
      this == RideStatus.requested ||
      this == RideStatus.searching ||
      this == RideStatus.driverAssigned ||
      this == RideStatus.driverArriving ||
      this == RideStatus.driverWaiting;

  String get displayLabel {
    switch (this) {
      case RideStatus.requested:
        return 'Ride Requested';
      case RideStatus.searching:
        return 'Searching for Driver';
      case RideStatus.driverAssigned:
        return 'Driver Assigned';
      case RideStatus.driverArriving:
        return 'Driver Arriving';
      case RideStatus.driverWaiting:
        return 'Driver Waiting at Pickup';
      case RideStatus.inProgress:
        return 'Ride in Progress';
      case RideStatus.completed:
        return 'Ride Completed';
      case RideStatus.cancelledByRider:
        return 'Cancelled by You';
      case RideStatus.cancelledByDriver:
        return 'Cancelled by Driver';
    }
  }

  /// Validates legal state-machine transitions to prevent inconsistent UI/ride states.
  bool canTransitionTo(RideStatus next) {
    if (this == next) return true;
    if (isTerminal) return false;

    switch (this) {
      case RideStatus.requested:
        return next == RideStatus.searching ||
            next == RideStatus.driverAssigned ||
            next == RideStatus.cancelledByRider;
      case RideStatus.searching:
        return next == RideStatus.driverAssigned ||
            next == RideStatus.cancelledByRider ||
            next == RideStatus.cancelledByDriver;
      case RideStatus.driverAssigned:
        return next == RideStatus.driverArriving ||
            next == RideStatus.driverWaiting ||
            next == RideStatus.inProgress ||
            next == RideStatus.cancelledByRider ||
            next == RideStatus.cancelledByDriver;
      case RideStatus.driverArriving:
        return next == RideStatus.driverWaiting ||
            next == RideStatus.inProgress ||
            next == RideStatus.cancelledByRider ||
            next == RideStatus.cancelledByDriver;
      case RideStatus.driverWaiting:
        return next == RideStatus.inProgress ||
            next == RideStatus.cancelledByRider ||
            next == RideStatus.cancelledByDriver;
      case RideStatus.inProgress:
        return next == RideStatus.completed;
      case RideStatus.completed:
      case RideStatus.cancelledByRider:
      case RideStatus.cancelledByDriver:
        return false;
    }
  }
}

/// Immutable ride domain entity.
class RideEntity extends Equatable {
  final String id;
  final String idempotencyKey;
  final LocationEntity pickup;
  final LocationEntity destination;
  final RideCategoryEntity category;
  final RideStatus status;
  final double distanceKm;
  final int estimatedDurationMinutes;
  final double estimatedFare;
  final double? finalFare;
  final DriverEntity? driver;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String paymentMethod;

  const RideEntity({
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
    this.paymentMethod = 'Visa •••• 4242',
  });

  RideEntity copyWith({
    RideStatus? status,
    double? finalFare,
    DriverEntity? driver,
    bool clearDriver = false,
    DateTime? startedAt,
    DateTime? completedAt,
  }) {
    return RideEntity(
      id: id,
      idempotencyKey: idempotencyKey,
      pickup: pickup,
      destination: destination,
      category: category,
      status: status ?? this.status,
      distanceKm: distanceKm,
      estimatedDurationMinutes: estimatedDurationMinutes,
      estimatedFare: estimatedFare,
      finalFare: finalFare ?? this.finalFare,
      driver: clearDriver ? null : (driver ?? this.driver),
      createdAt: createdAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      paymentMethod: paymentMethod,
    );
  }

  @override
  List<Object?> get props => [
        id,
        idempotencyKey,
        pickup,
        destination,
        category,
        status,
        distanceKm,
        estimatedDurationMinutes,
        estimatedFare,
        finalFare,
        driver,
        createdAt,
        startedAt,
        completedAt,
        paymentMethod,
      ];
}

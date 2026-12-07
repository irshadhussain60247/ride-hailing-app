import '../../../core/errors/failures.dart';
import '../../entities/ride_entity.dart';
import '../../repositories/ride_repository.dart';
import '../usecase.dart';

class CancelRideParams {
  final String rideId;
  final RideStatus currentStatus;
  final String? reason;

  const CancelRideParams({
    required this.rideId,
    required this.currentStatus,
    this.reason,
  });
}

class CancelRideUseCase implements UseCase<RideEntity, CancelRideParams> {
  final RideRepository _repository;

  CancelRideUseCase(this._repository);

  @override
  Future<Result<RideEntity>> call(CancelRideParams params) {
    // Domain guard: prevent cancelling an already completed or cancelled ride.
    if (!params.currentStatus.isCancellable) {
      return Future.value(
        ErrorResult(
          InvalidStateFailure(
            params.currentStatus == RideStatus.completed
                ? 'Cannot cancel a ride that has already been completed.'
                : 'This ride can no longer be cancelled (${params.currentStatus.displayLabel}).',
          ),
        ),
      );
    }
    return _repository.cancelRide(
      rideId: params.rideId,
      reason: params.reason,
    );
  }
}

import '../../../core/errors/failures.dart';
import '../../entities/fare_estimate_entity.dart';
import '../../entities/location_entity.dart';
import '../../repositories/ride_repository.dart';
import '../usecase.dart';

class EstimateFareParams {
  final LocationEntity pickup;
  final LocationEntity destination;

  const EstimateFareParams({
    required this.pickup,
    required this.destination,
  });
}

class EstimateFareUseCase
    implements UseCase<FareEstimateEntity, EstimateFareParams> {
  final RideRepository _repository;

  EstimateFareUseCase(this._repository);

  @override
  Future<Result<FareEstimateEntity>> call(EstimateFareParams params) {
    if (params.pickup == params.destination) {
      return Future.value(
        const ErrorResult(
          InvalidStateFailure('Pickup and destination cannot be the same.'),
        ),
      );
    }
    return _repository.estimateFares(
      pickup: params.pickup,
      destination: params.destination,
    );
  }
}

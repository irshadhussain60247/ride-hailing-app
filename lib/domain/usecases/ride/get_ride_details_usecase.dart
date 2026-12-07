import '../../../core/errors/failures.dart';
import '../../entities/ride_entity.dart';
import '../../repositories/ride_repository.dart';
import '../usecase.dart';

class GetRideDetailsUseCase implements UseCase<RideEntity, String> {
  final RideRepository _repository;

  GetRideDetailsUseCase(this._repository);

  @override
  Future<Result<RideEntity>> call(String rideId) {
    return _repository.getRideDetails(rideId);
  }
}

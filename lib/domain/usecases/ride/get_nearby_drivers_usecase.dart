import '../../../core/errors/failures.dart';
import '../../entities/driver_entity.dart';
import '../../repositories/ride_repository.dart';
import '../usecase.dart';

class NearbyDriversParams {
  final double latitude;
  final double longitude;

  const NearbyDriversParams({
    required this.latitude,
    required this.longitude,
  });
}

class GetNearbyDriversUseCase
    implements UseCase<List<DriverEntity>, NearbyDriversParams> {
  final RideRepository _repository;

  GetNearbyDriversUseCase(this._repository);

  @override
  Future<Result<List<DriverEntity>>> call(NearbyDriversParams params) {
    return _repository.getNearbyDrivers(
      latitude: params.latitude,
      longitude: params.longitude,
    );
  }
}

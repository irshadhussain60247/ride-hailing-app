import '../../../core/errors/failures.dart';
import '../../entities/location_entity.dart';
import '../../entities/ride_category_entity.dart';
import '../../entities/ride_entity.dart';
import '../../repositories/ride_repository.dart';
import '../usecase.dart';

class CreateRideParams {
  final LocationEntity pickup;
  final LocationEntity destination;
  final RideCategoryEntity category;
  final String idempotencyKey;
  final String paymentMethod;

  const CreateRideParams({
    required this.pickup,
    required this.destination,
    required this.category,
    required this.idempotencyKey,
    this.paymentMethod = 'Visa •••• 4242',
  });
}

class CreateRideUseCase implements UseCase<RideEntity, CreateRideParams> {
  final RideRepository _repository;

  CreateRideUseCase(this._repository);

  @override
  Future<Result<RideEntity>> call(CreateRideParams params) {
    return _repository.createRide(
      pickup: params.pickup,
      destination: params.destination,
      category: params.category,
      idempotencyKey: params.idempotencyKey,
      paymentMethod: params.paymentMethod,
    );
  }
}

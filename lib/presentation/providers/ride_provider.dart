import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/injection_container.dart';
import '../states/ride_state.dart';
import '../viewmodels/ride_viewmodel.dart';

final rideViewModelProvider =
    StateNotifierProvider<RideViewModel, RideUiState>((ref) {
  return RideViewModel(
    repository: ref.watch(rideRepositoryProvider),
    estimateFareUseCase: ref.watch(estimateFareUseCaseProvider),
    createRideUseCase: ref.watch(createRideUseCaseProvider),
    getRideDetailsUseCase: ref.watch(getRideDetailsUseCaseProvider),
    cancelRideUseCase: ref.watch(cancelRideUseCaseProvider),
    getNearbyDriversUseCase: ref.watch(getNearbyDriversUseCaseProvider),
  );
});

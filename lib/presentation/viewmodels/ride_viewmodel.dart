import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/realtime_socket_service.dart';
import '../../data/mappers/ride_mapper.dart';
import '../../data/models/driver_model.dart';
import '../../domain/entities/driver_offer_entity.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/entities/ride_category_entity.dart';
import '../../domain/entities/ride_entity.dart';
import '../../domain/repositories/ride_repository.dart';
import '../../domain/usecases/ride/cancel_ride_usecase.dart';
import '../../domain/usecases/ride/create_ride_usecase.dart';
import '../../domain/usecases/ride/estimate_fare_usecase.dart';
import '../../domain/usecases/ride/get_nearby_drivers_usecase.dart';
import '../../domain/usecases/ride/get_ride_details_usecase.dart';
import '../states/ride_state.dart';

class RideViewModel extends StateNotifier<RideUiState> {
  final RideRepository _repository;
  final EstimateFareUseCase _estimateFareUseCase;
  final CreateRideUseCase _createRideUseCase;
  final GetRideDetailsUseCase _getRideDetailsUseCase;
  final CancelRideUseCase _cancelRideUseCase;
  final GetNearbyDriversUseCase _getNearbyDriversUseCase;
  final Uuid _uuid;

  StreamSubscription<RideSocketEvent>? _eventSubscription;
  StreamSubscription<SocketConnectionState>? _connectionSubscription;
  Timer? _staleLocationTimer;

  RideViewModel({
    required RideRepository repository,
    required EstimateFareUseCase estimateFareUseCase,
    required CreateRideUseCase createRideUseCase,
    required GetRideDetailsUseCase getRideDetailsUseCase,
    required CancelRideUseCase cancelRideUseCase,
    required GetNearbyDriversUseCase getNearbyDriversUseCase,
    Uuid? uuid,
  })  : _repository = repository,
        _estimateFareUseCase = estimateFareUseCase,
        _createRideUseCase = createRideUseCase,
        _getRideDetailsUseCase = getRideDetailsUseCase,
        _cancelRideUseCase = cancelRideUseCase,
        _getNearbyDriversUseCase = getNearbyDriversUseCase,
        _uuid = uuid ?? const Uuid(),
        super(RideUiState.initial()) {
    _listenToSocketStreams();
  }

  void _listenToSocketStreams() {
    _eventSubscription = _repository.watchRideEvents().listen(_handleSocketEvent);
    _connectionSubscription =
        _repository.watchConnectionState().listen((connState) {
      state = state.copyWith(socketConnectionState: connState);
    });
  }

  Future<void> loadNearbyDrivers() async {
    state = state.copyWith(isLoadingDrivers: true, clearError: true);
    final result = await _getNearbyDriversUseCase(
      NearbyDriversParams(
        latitude: state.pickup.latitude,
        longitude: state.pickup.longitude,
      ),
    );
    result.fold(
      onFailure: (failure) {
        state = state.copyWith(
          isLoadingDrivers: false,
          errorMessage: failure.message,
        );
      },
      onSuccess: (drivers) {
        state = state.copyWith(
          isLoadingDrivers: false,
          nearbyDrivers: drivers,
          clearError: true,
        );
      },
    );
  }

  Future<RideEntity?> restoreActiveRideIfAny() async {
    final snapshot = await _repository.getActiveRideSnapshot();
    if (snapshot == null || snapshot.status.isTerminal) {
      return null;
    }
    state = state.copyWith(
      pickup: snapshot.pickup,
      destination: snapshot.destination,
      selectedCategory: snapshot.category,
      activeRide: snapshot,
    );
    await _repository.connectToRideUpdates(snapshot.id);
    return snapshot;
  }

  void setPickup(LocationEntity pickup) {
    state = state.copyWith(
      pickup: pickup,
      clearFareEstimate: true,
      clearSelectedCategory: true,
      clearIdempotencyKey: true,
      clearError: true,
    );
    loadNearbyDrivers();
  }

  void setDestination(LocationEntity destination) {
    state = state.copyWith(
      destination: destination,
      clearFareEstimate: true,
      clearSelectedCategory: true,
      clearIdempotencyKey: true,
      clearError: true,
    );
  }

  void swapLocations() {
    final dest = state.destination;
    if (dest == null) return;
    state = state.copyWith(
      pickup: dest,
      destination: state.pickup,
      clearFareEstimate: true,
      clearSelectedCategory: true,
      clearIdempotencyKey: true,
      clearError: true,
    );
    loadNearbyDrivers();
  }

  Future<bool> estimateFares() async {
    final destination = state.destination;
    if (destination == null) {
      state = state.copyWith(errorMessage: 'Please select a destination.');
      return false;
    }

    state = state.copyWith(isEstimating: true, clearError: true);
    final result = await _estimateFareUseCase(
      EstimateFareParams(
        pickup: state.pickup,
        destination: destination,
      ),
    );

    return result.fold(
      onFailure: (failure) {
        state = state.copyWith(
          isEstimating: false,
          errorMessage: failure.message,
        );
        return false;
      },
      onSuccess: (estimate) {
        state = state.copyWith(
          isEstimating: false,
          fareEstimate: estimate,
          selectedCategory:
              estimate.categories.isNotEmpty ? estimate.categories.first : null,
          clearError: true,
        );
        return true;
      },
    );
  }

  void selectCategory(RideCategoryEntity category) {
    state = state.copyWith(
      selectedCategory: category,
      clearIdempotencyKey: true,
      clearError: true,
    );
  }

  Future<void> loadRideHistory() async {
    final history = await _repository.getRideHistory();
    state = state.copyWith(rideHistory: history);
  }

  void setPaymentMethod(String method) {
    state = state.copyWith(paymentMethod: method);
  }

  bool applyPromoCode(String code) {
    final normalized = code.trim().toUpperCase();
    final baseFare = state.selectedCategory?.estimatedFare ?? 0.0;
    if (normalized == 'WELCOME20' || normalized == 'RIDE20') {
      final discount = double.parse((baseFare * 0.20).toStringAsFixed(2));
      state = state.copyWith(
        promoCode: normalized,
        promoDiscount: discount,
        clearError: true,
      );
      return true;
    }
    state = state.copyWith(
      errorMessage: 'Invalid promo code. Try WELCOME20 for 20% off.',
    );
    return false;
  }

  void clearPromoCode() {
    state = state.copyWith(clearPromo: true);
  }

  void setTipAmount(double tip) {
    state = state.copyWith(tipAmount: tip);
  }

  Future<void> acceptDriverOffer(DriverOfferEntity offer) async {
    final ride = state.activeRide;
    if (ride == null) return;
    await _repository.acceptDriverOffer(ride.id, offer.driver);
  }

  Future<void> confirmPickupAndStartRide() async {
    final ride = state.activeRide;
    if (ride == null) return;
    state = state.copyWith(
      infoBanner: 'Confirming pickup... Starting your trip!',
    );
    await _repository.confirmPickupAndStartRide(ride.id);
  }

  /// Books a ride with strict double-tap protection and Idempotency-Key reuse.
  Future<bool> bookRide() async {
    // Guard 1: Prevent concurrent booking requests from rapid taps.
    if (state.isBooking) return false;

    // Guard 2: Prevent booking a second ride while one is already active.
    if (state.activeRide != null && !state.activeRide!.status.isTerminal) {
      state = state.copyWith(
        errorMessage: 'You already have an active ride in progress.',
      );
      return false;
    }

    final destination = state.destination;
    final category = state.selectedCategory;
    if (destination == null || category == null) {
      state = state.copyWith(
        errorMessage: 'Select a destination and ride category first.',
      );
      return false;
    }

    // Reuse pending idempotency key on retries for the same booking intent.
    final idempotencyKey = state.pendingIdempotencyKey ?? _uuid.v4();
    state = state.copyWith(
      isBooking: true,
      pendingIdempotencyKey: idempotencyKey,
      clearError: true,
      clearInfoBanner: true,
    );

    final result = await _createRideUseCase(
      CreateRideParams(
        pickup: state.pickup,
        destination: destination,
        category: category,
        idempotencyKey: idempotencyKey,
        paymentMethod: state.paymentMethod,
      ),
    );

    return result.fold(
      onFailure: (failure) {
        state = state.copyWith(
          isBooking: false,
          errorMessage: failure.message,
        );
        return false;
      },
      onSuccess: (ride) async {
        state = state.copyWith(
          isBooking: false,
          activeRide: ride,
          driverOffers: const [],
          tipAmount: 0.0,
          clearIdempotencyKey: true,
          simulatedDriverProgress: 0.0,
          isDriverLocationStale: false,
          clearError: true,
        );
        await _repository.connectToRideUpdates(
          ride.id,
          baseFare: (category.estimatedFare - state.promoDiscount)
              .clamp(1.0, double.infinity),
        );
        _resetStaleLocationWatchdog();
        return true;
      },
    );
  }

  Future<bool> cancelActiveRide({String? reason}) async {
    final ride = state.activeRide;
    if (ride == null || state.isCancelling) return false;

    state = state.copyWith(isCancelling: true, clearError: true);
    final result = await _cancelRideUseCase(
      CancelRideParams(
        rideId: ride.id,
        currentStatus: ride.status,
        reason: reason,
      ),
    );

    return result.fold(
      onFailure: (failure) {
        state = state.copyWith(
          isCancelling: false,
          errorMessage: failure.message,
        );
        return false;
      },
      onSuccess: (cancelledRide) {
        _staleLocationTimer?.cancel();
        state = state.copyWith(
          isCancelling: false,
          activeRide: cancelledRide,
          clearError: true,
        );
        return true;
      },
    );
  }

  /// Called when the app returns from background to resynchronize active ride state.
  Future<void> onAppResumed() async {
    final ride = state.activeRide;
    if (ride == null || ride.status.isTerminal) return;

    final result = await _getRideDetailsUseCase(ride.id);
    result.fold(
      onFailure: (_) {
        // Keep current snapshot and ensure socket is reconnected.
        _repository.connectToRideUpdates(ride.id);
      },
      onSuccess: (freshRide) {
        state = state.copyWith(activeRide: freshRide);
        if (!freshRide.status.isTerminal) {
          _repository.connectToRideUpdates(freshRide.id);
        }
      },
    );
  }

  void _handleSocketEvent(RideSocketEvent event) {
    final current = state.activeRide;
    if (current == null || current.id != event.rideId) return;

    switch (event.type) {
      case RideSocketEventType.searchingForDriver:
        _transitionRideStatus(RideStatus.searching);
      case RideSocketEventType.driverOfferReceived:
        final driverMap = event.payload['driver'] as Map<String, dynamic>?;
        if (driverMap != null) {
          final driver = DriverModel.fromJson(driverMap).toEntity();
          final offer = DriverOfferEntity(
            offerId: event.payload['offer_id'] as String? ?? driver.id,
            driver: driver,
            offeredFare:
                (event.payload['offered_fare'] as num?)?.toDouble() ??
                    current.estimatedFare,
            etaMinutes:
                (event.payload['eta_minutes'] as num?)?.toInt() ??
                    driver.etaMinutes,
            distanceAwayKm:
                (event.payload['distance_away_km'] as num?)?.toDouble() ?? 1.0,
            expiresAt: DateTime.now().add(const Duration(seconds: 25)),
          );
          final exists =
              state.driverOffers.any((o) => o.offerId == offer.offerId);
          if (!exists) {
            state = state.copyWith(
              driverOffers: [...state.driverOffers, offer],
            );
          }
        }
      case RideSocketEventType.driverAssigned:
        final driverMap = event.payload['driver'] as Map<String, dynamic>?;
        final driver = driverMap != null
            ? DriverModel.fromJson(driverMap).toEntity()
            : current.driver;
        _transitionRideStatus(RideStatus.driverAssigned, driver: driver);
      case RideSocketEventType.driverArriving:
        _transitionRideStatus(RideStatus.driverArriving);
      case RideSocketEventType.driverWaiting:
        _staleLocationTimer?.cancel();
        _transitionRideStatus(
          RideStatus.driverWaiting,
          driver: current.driver?.copyWith(etaMinutes: 0),
        );
        state = state.copyWith(
          simulatedDriverProgress: 1.0,
          isDriverLocationStale: false,
        );
      case RideSocketEventType.driverLocationUpdate:
        final lat = (event.payload['latitude'] as num?)?.toDouble();
        final lng = (event.payload['longitude'] as num?)?.toDouble();
        final heading = (event.payload['heading'] as num?)?.toDouble();
        final eta = (event.payload['eta_minutes'] as num?)?.toInt();
        final progress = (event.payload['progress'] as num?)?.toDouble();
        final updatedDriver = current.driver?.copyWith(
          latitude: lat,
          longitude: lng,
          heading: heading,
          etaMinutes: eta,
        );
        final updatedRide = current.copyWith(driver: updatedDriver);
        state = state.copyWith(
          activeRide: updatedRide,
          isDriverLocationStale: false,
          lastDriverLocationAt: DateTime.now(),
          simulatedDriverProgress: progress ?? state.simulatedDriverProgress,
        );
        _resetStaleLocationWatchdog();
      case RideSocketEventType.rideStarted:
        state = state.copyWith(
          simulatedDriverProgress: 0.0,
          clearInfoBanner: true,
        );
        _transitionRideStatus(
          RideStatus.inProgress,
          startedAt: DateTime.now(),
        );
      case RideSocketEventType.rideCompleted:
        _staleLocationTimer?.cancel();
        final finalAmount =
            (current.estimatedFare - state.promoDiscount).clamp(1.0, 9999.0);
        _transitionRideStatus(
          RideStatus.completed,
          finalFare: double.parse(finalAmount.toStringAsFixed(2)),
          completedAt: DateTime.now(),
        );
        final completed = state.activeRide;
        if (completed != null) {
          _repository.saveRideToHistory(completed);
          loadRideHistory();
        }
        _repository.clearActiveRideSnapshot();
      case RideSocketEventType.driverCancelled:
        _staleLocationTimer?.cancel();
        _transitionRideStatus(
          RideStatus.cancelledByDriver,
          infoBanner: event.payload['reason'] as String? ??
              'Driver cancelled the ride. You can request another driver.',
        );
        _repository.clearActiveRideSnapshot();
      case RideSocketEventType.connectionLost:
        state = state.copyWith(
          infoBanner: 'Live connection interrupted. Reconnecting...',
        );
      case RideSocketEventType.connectionRestored:
        state = state.copyWith(clearInfoBanner: true);
    }
  }

  void _transitionRideStatus(
    RideStatus nextStatus, {
    dynamic driver,
    double? finalFare,
    DateTime? startedAt,
    DateTime? completedAt,
    String? infoBanner,
  }) {
    final current = state.activeRide;
    if (current == null) return;

    // State-machine guard: reject illegal transitions.
    if (!current.status.canTransitionTo(nextStatus)) {
      return;
    }

    final updated = current.copyWith(
      status: nextStatus,
      driver: driver ?? current.driver,
      finalFare: finalFare ?? current.finalFare,
      startedAt: startedAt ?? current.startedAt,
      completedAt: completedAt ?? current.completedAt,
    );

    state = state.copyWith(
      activeRide: updated,
      infoBanner: infoBanner ?? state.infoBanner,
    );

    if (!nextStatus.isTerminal) {
      _repository.saveActiveRideSnapshot(updated);
    }
  }

  void _resetStaleLocationWatchdog() {
    _staleLocationTimer?.cancel();
    final ride = state.activeRide;
    if (ride == null || ride.status.isTerminal) return;

    _staleLocationTimer = Timer(AppConstants.driverLocationStaleThreshold, () {
      final latest = state.activeRide;
      if (latest != null &&
          (latest.status == RideStatus.driverArriving ||
              latest.status == RideStatus.inProgress)) {
        state = state.copyWith(isDriverLocationStale: true);
      }
    });
  }

  void simulateDriverCancel() {
    final ride = state.activeRide;
    if (ride == null) return;
    _repository.simulateDriverCancel(ride.id);
  }

  void simulateLocationDropout(bool drop) {
    _repository.simulateLocationDropout(drop);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void resetRideFlow() {
    _staleLocationTimer?.cancel();
    _repository.disconnectFromRideUpdates();
    _repository.clearActiveRideSnapshot();
    state = state.copyWith(
      clearActiveRide: true,
      clearDestination: true,
      clearFareEstimate: true,
      clearSelectedCategory: true,
      clearIdempotencyKey: true,
      clearPromo: true,
      driverOffers: const [],
      tipAmount: 0.0,
      clearError: true,
      clearInfoBanner: true,
      isDriverLocationStale: false,
      simulatedDriverProgress: 0.0,
    );
  }

  @override
  void dispose() {
    _eventSubscription?.cancel();
    _connectionSubscription?.cancel();
    _staleLocationTimer?.cancel();
    super.dispose();
  }
}

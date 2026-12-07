import 'package:equatable/equatable.dart';
import '../../core/network/realtime_socket_service.dart';
import '../../domain/entities/driver_entity.dart';
import '../../domain/entities/driver_offer_entity.dart';
import '../../domain/entities/fare_estimate_entity.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/entities/ride_category_entity.dart';
import '../../domain/entities/ride_entity.dart';

/// Immutable UI state for the entire ride booking & tracking lifecycle.
class RideUiState extends Equatable {
  final LocationEntity pickup;
  final LocationEntity? destination;
  final List<DriverEntity> nearbyDrivers;
  final FareEstimateEntity? fareEstimate;
  final RideCategoryEntity? selectedCategory;
  final RideEntity? activeRide;
  final List<DriverOfferEntity> driverOffers;
  final List<RideEntity> rideHistory;
  final String paymentMethod;
  final String? promoCode;
  final double promoDiscount;
  final double tipAmount;
  final String pickupPin;

  // Loading & Mutation Locks
  final bool isLoadingDrivers;
  final bool isEstimating;
  final bool isBooking;
  final bool isCancelling;

  // Idempotency key bound to the current booking attempt
  final String? pendingIdempotencyKey;

  // Real-time WebSocket & Reliability Signals
  final SocketConnectionState socketConnectionState;
  final bool isDriverLocationStale;
  final DateTime? lastDriverLocationAt;
  final double simulatedDriverProgress;

  // Error / Feedback
  final String? errorMessage;
  final String? infoBanner;

  const RideUiState({
    required this.pickup,
    this.destination,
    this.nearbyDrivers = const [],
    this.fareEstimate,
    this.selectedCategory,
    this.activeRide,
    this.driverOffers = const [],
    this.rideHistory = const [],
    this.paymentMethod = 'Visa •••• 4242',
    this.promoCode,
    this.promoDiscount = 0.0,
    this.tipAmount = 0.0,
    this.pickupPin = '4829',
    this.isLoadingDrivers = false,
    this.isEstimating = false,
    this.isBooking = false,
    this.isCancelling = false,
    this.pendingIdempotencyKey,
    this.socketConnectionState = SocketConnectionState.disconnected,
    this.isDriverLocationStale = false,
    this.lastDriverLocationAt,
    this.simulatedDriverProgress = 0.0,
    this.errorMessage,
    this.infoBanner,
  });

  factory RideUiState.initial() {
    return const RideUiState(
      pickup: LocationEntity(
        id: 'loc_current',
        name: 'Downtown Financial District',
        address: '100 Market St, San Francisco, CA',
        latitude: 37.7749,
        longitude: -122.4194,
      ),
    );
  }

  RideUiState copyWith({
    LocationEntity? pickup,
    LocationEntity? destination,
    bool clearDestination = false,
    List<DriverEntity>? nearbyDrivers,
    FareEstimateEntity? fareEstimate,
    bool clearFareEstimate = false,
    RideCategoryEntity? selectedCategory,
    bool clearSelectedCategory = false,
    RideEntity? activeRide,
    bool clearActiveRide = false,
    List<DriverOfferEntity>? driverOffers,
    List<RideEntity>? rideHistory,
    String? paymentMethod,
    String? promoCode,
    bool clearPromo = false,
    double? promoDiscount,
    double? tipAmount,
    String? pickupPin,
    bool? isLoadingDrivers,
    bool? isEstimating,
    bool? isBooking,
    bool? isCancelling,
    String? pendingIdempotencyKey,
    bool clearIdempotencyKey = false,
    SocketConnectionState? socketConnectionState,
    bool? isDriverLocationStale,
    DateTime? lastDriverLocationAt,
    double? simulatedDriverProgress,
    String? errorMessage,
    bool clearError = false,
    String? infoBanner,
    bool clearInfoBanner = false,
  }) {
    return RideUiState(
      pickup: pickup ?? this.pickup,
      destination: clearDestination ? null : (destination ?? this.destination),
      nearbyDrivers: nearbyDrivers ?? this.nearbyDrivers,
      fareEstimate:
          clearFareEstimate ? null : (fareEstimate ?? this.fareEstimate),
      selectedCategory: clearSelectedCategory
          ? null
          : (selectedCategory ?? this.selectedCategory),
      activeRide: clearActiveRide ? null : (activeRide ?? this.activeRide),
      driverOffers: driverOffers ?? this.driverOffers,
      rideHistory: rideHistory ?? this.rideHistory,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      promoCode: clearPromo ? null : (promoCode ?? this.promoCode),
      promoDiscount: clearPromo ? 0.0 : (promoDiscount ?? this.promoDiscount),
      tipAmount: tipAmount ?? this.tipAmount,
      pickupPin: pickupPin ?? this.pickupPin,
      isLoadingDrivers: isLoadingDrivers ?? this.isLoadingDrivers,
      isEstimating: isEstimating ?? this.isEstimating,
      isBooking: isBooking ?? this.isBooking,
      isCancelling: isCancelling ?? this.isCancelling,
      pendingIdempotencyKey: clearIdempotencyKey
          ? null
          : (pendingIdempotencyKey ?? this.pendingIdempotencyKey),
      socketConnectionState:
          socketConnectionState ?? this.socketConnectionState,
      isDriverLocationStale:
          isDriverLocationStale ?? this.isDriverLocationStale,
      lastDriverLocationAt: lastDriverLocationAt ?? this.lastDriverLocationAt,
      simulatedDriverProgress:
          simulatedDriverProgress ?? this.simulatedDriverProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoBanner: clearInfoBanner ? null : (infoBanner ?? this.infoBanner),
    );
  }

  @override
  List<Object?> get props => [
        pickup,
        destination,
        nearbyDrivers,
        fareEstimate,
        selectedCategory,
        activeRide,
        driverOffers,
        rideHistory,
        paymentMethod,
        promoCode,
        promoDiscount,
        tipAmount,
        pickupPin,
        isLoadingDrivers,
        isEstimating,
        isBooking,
        isCancelling,
        pendingIdempotencyKey,
        socketConnectionState,
        isDriverLocationStale,
        lastDriverLocationAt,
        simulatedDriverProgress,
        errorMessage,
        infoBanner,
      ];
}

/// Lightweight wrapper for Riverpod `select` comparisons on RideStatus.
class RideUiStateStatusWrapper {
  final RideStatus? status;
  const RideUiStateStatusWrapper(this.status);

  @override
  bool operator ==(Object other) =>
      other is RideUiStateStatusWrapper && other.status == status;

  @override
  int get hashCode => status.hashCode;
}

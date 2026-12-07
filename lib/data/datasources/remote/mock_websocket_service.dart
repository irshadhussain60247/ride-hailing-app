import 'dart:async';
import '../../../core/network/realtime_socket_service.dart';
import 'mock_backend_interceptor.dart';

/// Realistic WebSocket simulation driving the full ride lifecycle:
/// searchingForDriver -> driverOfferReceived (x3) -> driverAssigned
/// -> driverArriving + 10 GPS ticks -> rideStarted + 12 GPS ticks -> rideCompleted.
class MockWebSocketService implements RealtimeSocketService {
  final MockBackendInterceptor? _backendStore;

  final _eventsController = StreamController<RideSocketEvent>.broadcast();
  final _connectionController =
      StreamController<SocketConnectionState>.broadcast();

  SocketConnectionState _currentConnection = SocketConnectionState.disconnected;
  final List<Timer> _activeTimers = [];
  String? _activeRideId;
  bool _dropLocationUpdates = false;
  bool _isDisposed = false;
  bool _driverAssignedForRide = false;

  MockWebSocketService({MockBackendInterceptor? backendStore})
      : _backendStore = backendStore;

  @override
  Stream<RideSocketEvent> get events => _eventsController.stream;

  @override
  Stream<SocketConnectionState> get connectionState =>
      _connectionController.stream;

  @override
  SocketConnectionState get currentConnectionState => _currentConnection;

  void _setConnectionState(SocketConnectionState state) {
    if (_isDisposed) return;
    _currentConnection = state;
    _connectionController.add(state);
  }

  void _emit(RideSocketEvent event) {
    if (_isDisposed || _activeRideId != event.rideId) return;
    _eventsController.add(event);
  }

  @override
  Future<void> connect(String rideId, {double? baseFare}) async {
    _cancelTimers();
    _activeRideId = rideId;
    _dropLocationUpdates = false;
    _driverAssignedForRide = false;
    _setConnectionState(SocketConnectionState.connecting);

    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (_isDisposed || _activeRideId != rideId) return;

    _setConnectionState(SocketConnectionState.connected);

    // Step 1: Searching for driver
    _backendStore?.updateRideStatusInStore(rideId, 'searching');
    _emit(RideSocketEvent(
      type: RideSocketEventType.searchingForDriver,
      rideId: rideId,
    ));

    final fare = baseFare ?? 18.50;

    final candidateOffers = [
      {
        'offer_id': 'off_1',
        'offered_fare': double.parse(fare.toStringAsFixed(2)),
        'eta_minutes': 3,
        'distance_away_km': 0.9,
        'driver': {
          'id': 'drv_01',
          'name': 'Marcus Vance',
          'rating': 4.95,
          'total_trips': 1842,
          'vehicle_model': 'Toyota Camry Hybrid',
          'vehicle_color': 'Midnight Silver',
          'license_plate': '7XRF-902',
          'latitude': 37.7785,
          'longitude': -122.4220,
          'heading': 135.0,
          'eta_minutes': 3,
          'phone_number': '+1 (555) 890-1122',
        },
      },
      {
        'offer_id': 'off_2',
        'offered_fare': double.parse((fare * 0.95).toStringAsFixed(2)),
        'eta_minutes': 5,
        'distance_away_km': 1.6,
        'driver': {
          'id': 'drv_02',
          'name': 'Elena Rostova',
          'rating': 4.98,
          'total_trips': 2410,
          'vehicle_model': 'Tesla Model 3',
          'vehicle_color': 'Pearl White',
          'license_plate': 'EV-8841',
          'latitude': 37.7720,
          'longitude': -122.4160,
          'heading': 120.0,
          'eta_minutes': 5,
          'phone_number': '+1 (555) 774-3310',
        },
      },
      {
        'offer_id': 'off_3',
        'offered_fare': double.parse((fare * 1.05).toStringAsFixed(2)),
        'eta_minutes': 2,
        'distance_away_km': 0.5,
        'driver': {
          'id': 'drv_03',
          'name': 'Tariq Al-Mansoor',
          'rating': 4.92,
          'total_trips': 1120,
          'vehicle_model': 'Honda Accord Touring',
          'vehicle_color': 'Obsidian Black',
          'license_plate': '9KLP-210',
          'latitude': 37.7765,
          'longitude': -122.4175,
          'heading': 210.0,
          'eta_minutes': 2,
          'phone_number': '+1 (555) 612-9045',
        },
      },
    ];

    // Emit incoming driver offers at 2.5s, 5.5s, 8.5s
    for (var i = 0; i < candidateOffers.length; i++) {
      _activeTimers.add(Timer(Duration(milliseconds: 2500 + (i * 3000)), () {
        if (_activeRideId != rideId || _driverAssignedForRide) return;
        _emit(RideSocketEvent(
          type: RideSocketEventType.driverOfferReceived,
          rideId: rideId,
          payload: candidateOffers[i],
        ));
      }));
    }

    // Auto-assign the first driver after 16s if user hasn't manually picked an offer
    _activeTimers.add(Timer(const Duration(seconds: 16), () {
      if (_activeRideId != rideId || _driverAssignedForRide) return;
      final defaultDriver =
          candidateOffers.first['driver'] as Map<String, dynamic>;
      acceptDriverOffer(rideId, defaultDriver);
    }));
  }

  @override
  Future<void> acceptDriverOffer(
    String rideId,
    Map<String, dynamic> driverJson,
  ) async {
    if (_activeRideId != rideId || _driverAssignedForRide) return;
    _driverAssignedForRide = true;
    _cancelTimers();

    _backendStore?.updateRideStatusInStore(
      rideId,
      'driverAssigned',
      driverJson: driverJson,
    );
    _emit(RideSocketEvent(
      type: RideSocketEventType.driverAssigned,
      rideId: rideId,
      payload: {'driver': driverJson},
    ));

    // Step 3: Driver arriving after 3s + 20 smooth 1.2-second GPS ticks (~24s approach)
    _activeTimers.add(Timer(const Duration(seconds: 3), () {
      if (_activeRideId != rideId) return;
      _backendStore?.updateRideStatusInStore(rideId, 'driverArriving');
      _emit(RideSocketEvent(
        type: RideSocketEventType.driverArriving,
        rideId: rideId,
        payload: {'eta_minutes': 4},
      ));
    }));

    const approachTicks = 20;
    for (var i = 1; i <= approachTicks; i++) {
      _activeTimers.add(Timer(Duration(milliseconds: 3400 + i * 1200), () {
        if (_activeRideId != rideId || _dropLocationUpdates) return;
        final progress = i / approachTicks;
        final startLat = (driverJson['latitude'] as num?)?.toDouble() ?? 37.7785;
        final startLng =
            (driverJson['longitude'] as num?)?.toDouble() ?? -122.4220;
        _emit(RideSocketEvent(
          type: RideSocketEventType.driverLocationUpdate,
          rideId: rideId,
          payload: {
            'latitude': startLat + ((37.7749 - startLat) * progress),
            'longitude': startLng + ((-122.4194 - startLng) * progress),
            'heading': 135.0,
            'eta_minutes': (4 - (progress * 3.5)).clamp(1, 4).round(),
            'progress': progress,
          },
        ));
      }));
    }

    // Step 4: Driver reaches pickup -> Waiting for rider confirmation (~28s)
    _activeTimers.add(Timer(const Duration(milliseconds: 28000), () {
      if (_activeRideId != rideId) return;
      _backendStore?.updateRideStatusInStore(rideId, 'driverWaiting');
      _emit(RideSocketEvent(
        type: RideSocketEventType.driverWaiting,
        rideId: rideId,
        payload: {'eta_minutes': 0},
      ));
    }));
  }

  @override
  Future<void> confirmPickupAndStartRide(String rideId) async {
    if (_activeRideId != rideId) return;
    _cancelTimers();

    // Start ride 1.5 seconds after user confirms pickup
    _activeTimers.add(Timer(const Duration(milliseconds: 1500), () {
      if (_activeRideId != rideId) return;
      _backendStore?.updateRideStatusInStore(rideId, 'inProgress');
      _emit(RideSocketEvent(
        type: RideSocketEventType.rideStarted,
        rideId: rideId,
        payload: {'started_at': DateTime.now().toIso8601String()},
      ));
    }));

    // Step 5: 25 smooth 1.2-second GPS ticks heading to destination (~30s trip)
    const tripTicks = 25;
    for (var i = 1; i <= tripTicks; i++) {
      _activeTimers.add(Timer(Duration(milliseconds: 1800 + i * 1200), () {
        if (_activeRideId != rideId || _dropLocationUpdates) return;
        final progress = i / tripTicks;
        _emit(RideSocketEvent(
          type: RideSocketEventType.driverLocationUpdate,
          rideId: rideId,
          payload: {
            'latitude': 37.7749 + (0.015 * progress),
            'longitude': -122.4194 + (0.022 * progress),
            'heading': 45.0,
            'eta_minutes': (12 - (progress * 11)).clamp(1, 12).round(),
            'progress': progress,
          },
        ));
      }));
    }

    // Step 6: Ride completed after ~32.5s
    _activeTimers.add(Timer(const Duration(milliseconds: 32500), () {
      if (_activeRideId != rideId) return;
      _backendStore?.updateRideStatusInStore(rideId, 'completed');
      _emit(RideSocketEvent(
        type: RideSocketEventType.rideCompleted,
        rideId: rideId,
        payload: {
          'completed_at': DateTime.now().toIso8601String(),
        },
      ));
    }));
  }

  @override
  void simulateDriverCancel(String rideId) {
    _cancelTimers();
    _backendStore?.updateRideStatusInStore(rideId, 'cancelledByDriver');
    _emit(RideSocketEvent(
      type: RideSocketEventType.driverCancelled,
      rideId: rideId,
      payload: {'reason': 'Driver encountered an unexpected vehicle issue.'},
    ));
  }

  @override
  void simulateLocationDropout(bool drop) {
    _dropLocationUpdates = drop;
  }

  @override
  Future<void> disconnect() async {
    _cancelTimers();
    _activeRideId = null;
    _driverAssignedForRide = false;
    _setConnectionState(SocketConnectionState.disconnected);
  }

  void _cancelTimers() {
    for (final timer in _activeTimers) {
      timer.cancel();
    }
    _activeTimers.clear();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _cancelTimers();
    _eventsController.close();
    _connectionController.close();
  }
}

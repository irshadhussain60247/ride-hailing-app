import 'dart:async';

enum SocketConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
}

/// Real-time event types emitted over WebSocket during a ride lifecycle.
enum RideSocketEventType {
  searchingForDriver,
  driverOfferReceived,
  driverAssigned,
  driverArriving,
  driverWaiting,
  driverLocationUpdate,
  rideStarted,
  rideCompleted,
  driverCancelled,
  connectionLost,
  connectionRestored,
}

class RideSocketEvent {
  final RideSocketEventType type;
  final String rideId;
  final Map<String, dynamic> payload;
  final DateTime timestamp;

  RideSocketEvent({
    required this.type,
    required this.rideId,
    this.payload = const {},
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

/// Abstract WebSocket contract supporting real or simulated real-time streams.
abstract class RealtimeSocketService {
  Stream<RideSocketEvent> get events;
  Stream<SocketConnectionState> get connectionState;
  SocketConnectionState get currentConnectionState;

  Future<void> connect(String rideId, {double? baseFare});
  Future<void> acceptDriverOffer(String rideId, Map<String, dynamic> driverJson);
  Future<void> confirmPickupAndStartRide(String rideId);
  Future<void> disconnect();
  void simulateDriverCancel(String rideId);
  void simulateLocationDropout(bool drop);
  void dispose();
}

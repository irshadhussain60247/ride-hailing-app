import 'package:flutter_test/flutter_test.dart';
import 'package:ride_hailing_app/domain/entities/ride_entity.dart';

void main() {
  group('RideStatus state machine transitions', () {
    test('allows valid forward lifecycle transitions', () {
      expect(RideStatus.requested.canTransitionTo(RideStatus.searching), isTrue);
      expect(
        RideStatus.searching.canTransitionTo(RideStatus.driverAssigned),
        isTrue,
      );
      expect(
        RideStatus.driverAssigned.canTransitionTo(RideStatus.driverArriving),
        isTrue,
      );
      expect(
        RideStatus.driverArriving.canTransitionTo(RideStatus.driverWaiting),
        isTrue,
      );
      expect(
        RideStatus.driverWaiting.canTransitionTo(RideStatus.inProgress),
        isTrue,
      );
      expect(
        RideStatus.driverArriving.canTransitionTo(RideStatus.inProgress),
        isTrue,
      );
      expect(
        RideStatus.inProgress.canTransitionTo(RideStatus.completed),
        isTrue,
      );
    });

    test('blocks illegal backwards or terminal transitions', () {
      expect(
        RideStatus.completed.canTransitionTo(RideStatus.cancelledByRider),
        isFalse,
      );
      expect(
        RideStatus.completed.canTransitionTo(RideStatus.inProgress),
        isFalse,
      );
      expect(
        RideStatus.cancelledByDriver.canTransitionTo(RideStatus.driverAssigned),
        isFalse,
      );
      expect(
        RideStatus.inProgress.canTransitionTo(RideStatus.searching),
        isFalse,
      );
    });

    test('isCancellable is false for inProgress and terminal states', () {
      expect(RideStatus.requested.isCancellable, isTrue);
      expect(RideStatus.searching.isCancellable, isTrue);
      expect(RideStatus.driverAssigned.isCancellable, isTrue);
      expect(RideStatus.driverArriving.isCancellable, isTrue);

      expect(RideStatus.inProgress.isCancellable, isFalse);
      expect(RideStatus.completed.isCancellable, isFalse);
      expect(RideStatus.cancelledByRider.isCancellable, isFalse);
      expect(RideStatus.cancelledByDriver.isCancellable, isFalse);
    });
  });
}

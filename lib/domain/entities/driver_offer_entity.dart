import 'package:equatable/equatable.dart';
import 'driver_entity.dart';

/// Represents a real-time driver offer received during driver matching.
class DriverOfferEntity extends Equatable {
  final String offerId;
  final DriverEntity driver;
  final double offeredFare;
  final int etaMinutes;
  final double distanceAwayKm;
  final DateTime expiresAt;

  const DriverOfferEntity({
    required this.offerId,
    required this.driver,
    required this.offeredFare,
    required this.etaMinutes,
    required this.distanceAwayKm,
    required this.expiresAt,
  });

  @override
  List<Object?> get props => [
        offerId,
        driver,
        offeredFare,
        etaMinutes,
        distanceAwayKm,
        expiresAt,
      ];
}

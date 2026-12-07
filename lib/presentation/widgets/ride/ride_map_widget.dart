import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import '../../../core/colors/app_colors.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../domain/entities/driver_entity.dart';
import '../../../domain/entities/location_entity.dart';

/// Interactive & smoothly animated map widget.
/// Uses Google Maps when `GOOGLE_MAPS_API_KEY` is provided via `--dart-define`,
/// and renders a pan/zoomable, 60fps animated vector city map by default.
class RideMapWidget extends StatefulWidget {
  final LocationEntity pickup;
  final LocationEntity? destination;
  final List<DriverEntity> nearbyDrivers;
  final DriverEntity? assignedDriver;
  final bool showSearchRadar;
  final bool showRoute;
  final double driverProgress; // 0.0 to 1.0 along route
  final bool isTripInProgress;

  const RideMapWidget({
    super.key,
    required this.pickup,
    this.destination,
    this.nearbyDrivers = const [],
    this.assignedDriver,
    this.showSearchRadar = false,
    this.showRoute = false,
    this.driverProgress = 0.0,
    this.isTripInProgress = false,
  });

  @override
  State<RideMapWidget> createState() => _RideMapWidgetState();
}

class _RideMapWidgetState extends State<RideMapWidget>
    with TickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final AnimationController _driverMoveController;
  final TransformationController _transformController =
      TransformationController();

  double _fromProgress = 0.0;
  double _toProgress = 0.0;
  bool _isPanningModified = false;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _driverMoveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
    _fromProgress = widget.driverProgress;
    _toProgress = widget.driverProgress;

    _transformController.addListener(() {
      final isIdentity = _transformController.value.isIdentity();
      if (_isPanningModified == isIdentity) {
        setState(() => _isPanningModified = !isIdentity);
      }
    });
  }

  @override
  void didUpdateWidget(covariant RideMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.driverProgress != widget.driverProgress) {
      _fromProgress = _currentInterpolatedProgress;
      _toProgress = widget.driverProgress;
      _driverMoveController.forward(from: 0.0);
    }
  }

  double get _currentInterpolatedProgress {
    final t = Curves.easeInOut.transform(_driverMoveController.value);
    return _fromProgress + ((_toProgress - _fromProgress) * t);
  }

  void _recenterMap() {
    _transformController.value = Matrix4.identity();
  }

  @override
  void dispose() {
    _ambientController.dispose();
    _driverMoveController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ApiEndpoints.googleMapsApiKey.isNotEmpty) {
      return _buildGoogleMap();
    }
    return _buildInteractiveVectorMap(context);
  }

  Widget _buildGoogleMap() {
    final markers = <gmaps.Marker>{
      gmaps.Marker(
        markerId: const gmaps.MarkerId('pickup'),
        position: gmaps.LatLng(widget.pickup.latitude, widget.pickup.longitude),
        infoWindow: gmaps.InfoWindow(title: widget.pickup.name),
      ),
      if (widget.destination != null)
        gmaps.Marker(
          markerId: const gmaps.MarkerId('destination'),
          position: gmaps.LatLng(
            widget.destination!.latitude,
            widget.destination!.longitude,
          ),
          infoWindow: gmaps.InfoWindow(title: widget.destination!.name),
        ),
      if (widget.assignedDriver != null)
        gmaps.Marker(
          markerId: gmaps.MarkerId(widget.assignedDriver!.id),
          position: gmaps.LatLng(
            widget.assignedDriver!.latitude,
            widget.assignedDriver!.longitude,
          ),
          infoWindow: gmaps.InfoWindow(title: widget.assignedDriver!.name),
        ),
    };

    return gmaps.GoogleMap(
      initialCameraPosition: gmaps.CameraPosition(
        target: gmaps.LatLng(widget.pickup.latitude, widget.pickup.longitude),
        zoom: 14.2,
      ),
      markers: markers,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
    );
  }

  Widget _buildInteractiveVectorMap(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        InteractiveViewer(
          transformationController: _transformController,
          minScale: 0.9,
          maxScale: 2.6,
          boundaryMargin: const EdgeInsets.all(60),
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _ambientController,
              _driverMoveController,
            ]),
            builder: (context, _) {
              return CustomPaint(
                painter: _CityMapPainter(
                  isDark: isDark,
                  ambientValue: _ambientController.value,
                  showSearchRadar: widget.showSearchRadar,
                  showRoute: widget.showRoute && widget.destination != null,
                  nearbyDriversCount: widget.nearbyDrivers.length,
                  hasAssignedDriver: widget.assignedDriver != null,
                  driverProgress: _currentInterpolatedProgress,
                  isTripInProgress: widget.isTripInProgress,
                  pickup: widget.pickup,
                  destination: widget.destination,
                ),
                child: const SizedBox.expand(),
              );
            },
          ),
        ),
        if (_isPanningModified)
          Positioned(
            right: 16,
            top: 96,
            child: FloatingActionButton.small(
              heroTag: 'recenter_map_btn',
              onPressed: _recenterMap,
              tooltip: 'Re-center map',
              child: const Icon(Icons.my_location_rounded, size: 18),
            ),
          ),
      ],
    );
  }
}

class _CityMapPainter extends CustomPainter {
  final bool isDark;
  final double ambientValue;
  final bool showSearchRadar;
  final bool showRoute;
  final int nearbyDriversCount;
  final bool hasAssignedDriver;
  final double driverProgress;
  final bool isTripInProgress;
  final LocationEntity pickup;
  final LocationEntity? destination;

  _CityMapPainter({
    required this.isDark,
    required this.ambientValue,
    required this.showSearchRadar,
    required this.showRoute,
    required this.nearbyDriversCount,
    required this.hasAssignedDriver,
    required this.driverProgress,
    required this.isTripInProgress,
    required this.pickup,
    this.destination,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = isDark ? const Color(0xFF0F172A) : const Color(0xFFEEF2F6);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Park & Water accents
    final parkPaint = Paint()
      ..color = isDark
          ? const Color(0xFF064E3B).withValues(alpha: 0.35)
          : AppColors.mapPark.withValues(alpha: 0.65);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.08, size.height * 0.14, 96, 68),
        const Radius.circular(14),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.66, size.height * 0.54, 110, 78),
        const Radius.circular(18),
      ),
      parkPaint,
    );

    final waterPaint = Paint()
      ..color = isDark
          ? const Color(0xFF1E3A8A).withValues(alpha: 0.35)
          : AppColors.mapWater.withValues(alpha: 0.85);
    final riverPath = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.70,
        size.width,
        size.height * 0.85,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(riverPath, waterPaint);

    // City Road Grid
    final minorRoad = Paint()
      ..color = isDark ? const Color(0xFF1E293B) : Colors.white
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;
    final majorRoad = Paint()
      ..color = isDark ? const Color(0xFF334155) : Colors.white
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke;

    for (var i = 1; i <= 5; i++) {
      final y = size.height * (i * 0.16);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), minorRoad);
    }
    for (var i = 1; i <= 4; i++) {
      final x = size.width * (i * 0.22);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), minorRoad);
    }
    // Diagonal Avenues
    canvas.drawLine(
      Offset(0, size.height * 0.36),
      Offset(size.width, size.height * 0.22),
      majorRoad,
    );
    canvas.drawLine(
      Offset(size.width * 0.18, 0),
      Offset(size.width * 0.76, size.height),
      majorRoad,
    );

    // Street Labels
    _drawLabel(
      canvas,
      'Market St',
      Offset(size.width * 0.12, size.height * 0.31),
    );
    _drawLabel(
      canvas,
      'Embarcadero',
      Offset(size.width * 0.62, size.height * 0.15),
    );

    final pickupPos = _projectLatLng(
      pickup.latitude,
      pickup.longitude,
      size,
    );
    final destPos = destination != null
        ? _projectDestinationFromPickup(pickup, destination!, pickupPos, size)
        : Offset(size.width * 0.76, size.height * 0.24);
    final mid = Offset.lerp(pickupPos, destPos, 0.5)!;
    final perp = Offset(-(destPos.dy - pickupPos.dy), destPos.dx - pickupPos.dx);
    final controlPos = mid + (perp * 0.22);

    // Search Radar Pulse (4 pulses per 8s ambient cycle)
    if (showSearchRadar) {
      final radarCycle = (ambientValue * 4) % 1.0;
      for (var i = 0; i < 2; i++) {
        final phase = (radarCycle + i * 0.5) % 1.0;
        final radius = 24 + (phase * 95);
        final radarPaint = Paint()
          ..color = AppColors.primaryAccent.withValues(alpha: (1 - phase) * 0.35)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(pickupPos, radius, radarPaint);
      }
    }

    // Route Polyline
    if (showRoute) {
      final routePath = Path()
        ..moveTo(pickupPos.dx, pickupPos.dy)
        ..quadraticBezierTo(
          controlPos.dx,
          controlPos.dy,
          destPos.dx,
          destPos.dy,
        );

      final routeShadow = Paint()
        ..color = AppColors.routeLine.withValues(alpha: 0.22)
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final routePaint = Paint()
        ..color = AppColors.routeLine
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      canvas.drawPath(routePath, routeShadow);
      canvas.drawPath(routePath, routePaint);

      // Animated pulse dot gliding along the route
      final flowT = (ambientValue * 2) % 1.0;
      final flowPos = _quadBezier(pickupPos, controlPos, destPos, flowT);
      canvas.drawCircle(
        flowPos,
        4.5,
        Paint()..color = Colors.white.withValues(alpha: 0.9),
      );

      // Destination Pin + Label
      _drawPin(canvas, destPos, AppColors.destinationPin);
      _drawLocationBadge(
        canvas,
        destination!.name,
        destPos + const Offset(0, -24),
      );
    }

    // Pickup Pin + Label
    _drawPin(canvas, pickupPos, AppColors.pickupPin);
    _drawLocationBadge(
      canvas,
      pickup.name,
      pickupPos + const Offset(0, 22),
    );

    // Cruising nearby drivers along streets when no driver assigned yet
    if (!hasAssignedDriver && nearbyDriversCount > 0) {
      final loop = ambientValue; // 0.0 -> 1.0 over 8s
      final pingPong = loop < 0.5 ? loop * 2 : (1.0 - loop) * 2;
      final routes = [
        (
          Offset(size.width * 0.10, size.height * 0.32),
          Offset(size.width * 0.44, size.height * 0.32),
        ),
        (
          Offset(size.width * 0.44, size.height * 0.54),
          Offset(size.width * 0.44, size.height * 0.24),
        ),
        (
          Offset(size.width * 0.66, size.height * 0.48),
          Offset(size.width * 0.32, size.height * 0.48),
        ),
        (
          Offset(size.width * 0.22, size.height * 0.64),
          Offset(size.width * 0.22, size.height * 0.28),
        ),
      ];
      final count = math.min(nearbyDriversCount, routes.length);
      for (var i = 0; i < count; i++) {
        final t = (pingPong + i * 0.23) % 1.0;
        final pos = Offset.lerp(routes[i].$1, routes[i].$2, t)!;
        final angle = (routes[i].$2 - routes[i].$1).direction;
        _drawCarMarker(canvas, pos, angle: angle, isAssigned: false);
      }
    }

    // Assigned / Live Moving Driver Marker (smoothly interpolated at 60fps)
    if (hasAssignedDriver) {
      final Offset carPos;
      final double angle;
      final t = driverProgress.clamp(0.0, 1.0);
      if (isTripInProgress) {
        carPos = _quadBezier(pickupPos, controlPos, destPos, t);
        final nextPos =
            _quadBezier(pickupPos, controlPos, destPos, (t + 0.02).clamp(0, 1));
        angle = (nextPos - carPos).distance > 0.01
            ? (nextPos - carPos).direction
            : -0.4;
      } else {
        final startPos = Offset(size.width * 0.14, size.height * 0.22);
        final approachCtrl = Offset(size.width * 0.28, size.height * 0.28);
        carPos = _quadBezier(startPos, approachCtrl, pickupPos, t);
        final nextPos = _quadBezier(
          startPos,
          approachCtrl,
          pickupPos,
          (t + 0.02).clamp(0, 1),
        );
        angle = (nextPos - carPos).distance > 0.01
            ? (nextPos - carPos).direction
            : 0.7;
      }
      _drawCarMarker(canvas, carPos, angle: angle, isAssigned: true);
    }
  }

  Offset _projectLatLng(double lat, double lng, Size size) {
    // Map SF region (~37.60..37.82, -122.50..-122.36) into safe canvas bounds
    final normX = ((lng + 122.49) / 0.13).clamp(0.16, 0.84);
    final normY = (1.0 - ((lat - 37.62) / 0.20)).clamp(0.18, 0.58);
    return Offset(size.width * normX, size.height * normY);
  }

  Offset _projectDestinationFromPickup(
    LocationEntity p,
    LocationEntity d,
    Offset pickupPx,
    Size size,
  ) {
    final dLng = d.longitude - p.longitude;
    final dLat = p.latitude - d.latitude; // north is negative Y
    final dist = math.sqrt(dLng * dLng + dLat * dLat);
    if (dist < 1e-6) return pickupPx + const Offset(40, -40);

    // Non-linear scale so near destinations (~0.02 deg) and far ones (~0.16 deg)
    // both stay inside the visible map area while clearly showing distance differences.
    final visualRadius = (math.pow(dist / 0.16, 0.55) * (size.width * 0.42))
        .clamp(48.0, size.width * 0.50);
    final dirX = dLng / dist;
    final dirY = dLat / dist;

    final rawX = pickupPx.dx + dirX * visualRadius;
    final rawY = pickupPx.dy + dirY * visualRadius;
    return Offset(
      rawX.clamp(size.width * 0.12, size.width * 0.88),
      rawY.clamp(size.height * 0.14, size.height * 0.62),
    );
  }

  void _drawLocationBadge(Canvas canvas, String text, Offset center) {
    final shortText = text.length > 18 ? '${text.substring(0, 17)}…' : text;
    final tp = TextPainter(
      text: TextSpan(
        text: shortText,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: isDark ? Colors.white : AppColors.textPrimaryLight,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: tp.width + 14,
        height: tp.height + 8,
      ),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = (isDark ? AppColors.surfaceDark : Colors.white)
            .withValues(alpha: 0.92),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = isDark ? AppColors.borderDark : AppColors.borderLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  Offset _quadBezier(Offset p0, Offset p1, Offset p2, double t) {
    final u = 1.0 - t;
    return Offset(
      u * u * p0.dx + 2 * u * t * p1.dx + t * t * p2.dx,
      u * u * p0.dy + 2 * u * t * p1.dy + t * t * p2.dy,
    );
  }

  void _drawLabel(Canvas canvas, String text, Offset pos) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: (isDark ? Colors.white : AppColors.textMutedLight)
              .withValues(alpha: 0.65),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos);
  }

  void _drawPin(Canvas canvas, Offset pos, Color color) {
    final outer = Paint()..color = color.withValues(alpha: 0.22);
    canvas.drawCircle(pos, 18, outer);

    final inner = Paint()..color = color;
    canvas.drawCircle(pos, 10, inner);

    final centerDot = Paint()..color = Colors.white;
    canvas.drawCircle(pos, 4, centerDot);
  }

  void _drawCarMarker(
    Canvas canvas,
    Offset pos, {
    required double angle,
    required bool isAssigned,
  }) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);

    final bg = Paint()
      ..color = isAssigned ? AppColors.primary : Colors.white
      ..style = PaintingStyle.fill;
    final border = Paint()
      ..color = isAssigned ? AppColors.primaryAccent : AppColors.borderLight
      ..strokeWidth = isAssigned ? 2.5 : 1.5
      ..style = PaintingStyle.stroke;

    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 28, height: 18),
      const Radius.circular(7),
    );
    canvas.drawRRect(rect, bg);
    canvas.drawRRect(rect, border);

    final windshield = Paint()
      ..color = isAssigned ? AppColors.primaryAccent : AppColors.textMutedLight;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(3, 0), width: 9, height: 11),
        const Radius.circular(3),
      ),
      windshield,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CityMapPainter oldDelegate) {
    return oldDelegate.ambientValue != ambientValue ||
        oldDelegate.showSearchRadar != showSearchRadar ||
        oldDelegate.showRoute != showRoute ||
        oldDelegate.driverProgress != driverProgress ||
        oldDelegate.hasAssignedDriver != hasAssignedDriver ||
        oldDelegate.isTripInProgress != isTripInProgress ||
        oldDelegate.pickup != pickup ||
        oldDelegate.destination != destination ||
        oldDelegate.isDark != isDark;
  }
}

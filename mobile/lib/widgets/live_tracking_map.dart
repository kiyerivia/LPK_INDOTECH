import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import 'google_map_embed_stub.dart'
    if (dart.library.js_interop) 'google_map_embed_web.dart'
    as gmaps;

/// Gojek/Grab-style Live Pickup Tracking Map + Google Street View switcher.
/// Displays Mitra's real-time OTW status, ETA, route polyline, and Street View toggle.
class LiveTrackingMap extends StatefulWidget {
  final BookingOrder order;
  final Future<void> Function()? onRefresh;

  const LiveTrackingMap({
    super.key,
    required this.order,
    this.onRefresh,
  });

  @override
  State<LiveTrackingMap> createState() => _LiveTrackingMapState();
}

class _LiveTrackingMapState extends State<LiveTrackingMap> {
  bool _streetView = false;

  String get _statusHeadline {
    switch (widget.order.stage) {
      case TripStage.pending:
        return 'Menunggu Konfirmasi Mitra';
      case TripStage.accepted:
        return 'Mitra Siap Berangkat (${widget.order.liveDistanceKm} km)';
      case TripStage.onTheWay:
        return 'Mitra Sedang OTW • ±${widget.order.estimatedEtaMinutes} mnt (${widget.order.liveDistanceKm} km)';
      case TripStage.arrived:
        return 'Mitra Sudah Tiba di Titik Jemput';
      case TripStage.training:
        return 'Sesi Latihan Berlangsung';
      case TripStage.completed:
        return 'Sesi Selesai';
      case TripStage.rejected:
        return 'Order Dialihkan';
    }
  }

  Color get _statusColor {
    switch (widget.order.stage) {
      case TripStage.pending:
        return AppColors.amber;
      case TripStage.accepted:
        return AppColors.primary;
      case TripStage.onTheWay:
      case TripStage.arrived:
        return AppColors.emerald;
      case TripStage.training:
        return AppColors.purple;
      case TripStage.completed:
      case TripStage.rejected:
        return AppColors.textMuted;
    }
  }

  double get _progressRatio {
    switch (widget.order.stage) {
      case TripStage.pending:
        return 0.08;
      case TripStage.accepted:
        return 0.18;
      case TripStage.onTheWay:
        return 0.58;
      case TripStage.arrived:
      case TripStage.training:
      case TripStage.completed:
        return 1.0;
      case TripStage.rejected:
        return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final embed = gmaps.buildLiveRouteMapEmbed(
      driverLat: order.driverLat,
      driverLng: order.driverLng,
      pickupLat: order.pickupLat,
      pickupLng: order.pickupLng,
      streetView: _streetView,
    );

    return Container(
      key: ValueKey('live-tracking-card-${order.id}'),
      decoration: BoxDecoration(
        color: AppColors.backgroundAlt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _statusColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 8),
            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: _statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    _statusHeadline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (widget.onRefresh != null)
                  GestureDetector(
                    onTap: () => widget.onRefresh?.call(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.refresh_rounded, size: 13, color: AppColors.primary),
                          SizedBox(width: 4),
                          Text(
                            'Perbarui',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Expanded(
                  child: _ModeTabButton(
                    key: const ValueKey('tracking-mode-map'),
                    label: 'Peta Jalan',
                    icon: Icons.map_rounded,
                    active: !_streetView,
                    onTap: () => setState(() => _streetView = false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ModeTabButton(
                    key: const ValueKey('tracking-mode-streetview'),
                    label: 'Street View',
                    icon: Icons.streetview_rounded,
                    active: _streetView,
                    onTap: () => setState(() => _streetView = true),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          SizedBox(
            height: 192,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (embed != null)
                    embed
                  else
                    _VectorLiveRouteFallback(
                      order: order,
                      streetView: _streetView,
                      progress: _progressRatio,
                      statusColor: _statusColor,
                    ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: GestureDetector(
                      onTap: () {
                        if (_streetView) {
                          gmaps.openGoogleStreetView(order.driverLat, order.driverLng);
                        } else {
                          gmaps.openGoogleDirections(
                            fromLat: order.driverLat,
                            fromLng: order.driverLng,
                            toLat: order.pickupLat,
                            toLng: order.pickupLng,
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.borderSubtle),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _streetView ? Icons.streetview_rounded : Icons.open_in_new_rounded,
                              size: 13,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _streetView ? 'Buka Street View 360' : 'Buka Google Maps',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Row(
              children: [
                const Icon(Icons.my_location_rounded, size: 13, color: AppColors.textMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    order.trackingNote.isNotEmpty
                        ? '${order.trackingNote} • Posisi ${order.driverLat.toStringAsFixed(4)}, ${order.driverLng.toStringAsFixed(4)}'
                        : 'Posisi Mitra: ${order.driverLat.toStringAsFixed(4)}, ${order.driverLng.toStringAsFixed(4)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ModeTabButton({
    super.key,
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.borderSubtle,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 13.5,
              color: active ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: active ? Colors.white : AppColors.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VectorLiveRouteFallback extends StatelessWidget {
  final BookingOrder order;
  final bool streetView;
  final double progress;
  final Color statusColor;

  const _VectorLiveRouteFallback({
    required this.order,
    required this.streetView,
    required this.progress,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    if (streetView) {
      return Container(
        color: const Color(0xFF2B2825),
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.streetview_rounded, color: Color(0xFFFDE047), size: 34),
            const SizedBox(height: 6),
            Text(
              'Street View Lokasi ${order.instructorName}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Koordinat ${order.driverLat.toStringAsFixed(4)}, ${order.driverLng.toStringAsFixed(4)} • ${order.carInfo}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      );
    }

    return Container(
      color: const Color(0xFFF3EFE8),
      child: CustomPaint(
        painter: _LiveRoutePainter(
          progress: progress,
          statusColor: statusColor,
        ),
        child: Stack(
          children: [
            Positioned(
              left: 10,
              top: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.carInfo,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.directions_car_rounded, size: 12, color: statusColor),
                    const SizedBox(width: 4),
                    const Text(
                      'Posisi Mitra',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.location_on_rounded, size: 12, color: AppColors.primary),
                    const SizedBox(width: 3),
                    const Text(
                      'Titik Jemput',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveRoutePainter extends CustomPainter {
  final double progress;
  final Color statusColor;

  const _LiveRoutePainter({
    required this.progress,
    required this.statusColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final streetPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (var y = 26.0; y < size.height; y += 44) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y - 6), streetPaint);
    }
    for (var x = 42.0; x < size.width; x += 68) {
      canvas.drawLine(Offset(x, 0), Offset(x + 8, size.height), streetPaint);
    }

    final start = Offset(size.width * 0.2, size.height * 0.68);
    final mid = Offset(size.width * 0.48, size.height * 0.48);
    final end = Offset(size.width * 0.8, size.height * 0.3);

    final bgRoute = Paint()
      ..color = statusColor.withValues(alpha: 0.24)
      ..strokeWidth = 4.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(mid.dx, mid.dy)
      ..lineTo(end.dx, end.dy);
    canvas.drawPath(path, bgRoute);

    final driverPos = progress <= 0.5
        ? Offset.lerp(start, mid, progress * 2)!
        : Offset.lerp(mid, end, (progress - 0.5) * 2)!;

    final activeRoute = Paint()
      ..color = statusColor
      ..strokeWidth = 4.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final donePath = Path()..moveTo(start.dx, start.dy);
    if (progress <= 0.5) {
      donePath.lineTo(driverPos.dx, driverPos.dy);
    } else {
      donePath
        ..lineTo(mid.dx, mid.dy)
        ..lineTo(driverPos.dx, driverPos.dy);
    }
    canvas.drawPath(donePath, activeRoute);

    // Pickup pin
    canvas.drawCircle(
      end,
      10,
      Paint()..color = AppColors.primary.withValues(alpha: 0.22),
    );
    canvas.drawCircle(end, 6, Paint()..color = AppColors.primary);

    // Live driver marker
    canvas.drawCircle(
      driverPos,
      12,
      Paint()..color = statusColor.withValues(alpha: 0.25),
    );
    canvas.drawCircle(driverPos, 7.5, Paint()..color = statusColor);
    canvas.drawCircle(driverPos, 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _LiveRoutePainter old) =>
      old.progress != progress || old.statusColor != statusColor;
}

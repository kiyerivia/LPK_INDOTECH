import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/google_map_embed_stub.dart'
    if (dart.library.js_interop) '../../widgets/google_map_embed_web.dart'
    as gmaps;

class MitraOrderScreen extends StatelessWidget {
  final AppState appState;
  final VoidCallback onGoToEval;

  const MitraOrderScreen({
    super.key,
    required this.appState,
    required this.onGoToEval,
  });

  @override
  Widget build(BuildContext context) {
    final isVerifiedInstructor = appState.instructors.any(
      (i) => i.name.toLowerCase() == appState.userName.toLowerCase(),
    );
    final pendingOrders = appState.orders.where((o) => o.stage == TripStage.pending).toList();
    final activeTrips = appState.orders
        .where((o) =>
            o.stage == TripStage.accepted ||
            o.stage == TripStage.onTheWay ||
            o.stage == TripStage.arrived ||
            o.stage == TripStage.training)
        .toList();

    return RefreshIndicator(
      onRefresh: appState.refreshSync,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Compact Single-Row CIJ Driver Status Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: AppTheme.matteBanner(
              color: appState.mitraIsOnline ? AppColors.primary : const Color(0xFF44403C),
              radius: 18,
            ),
            child: Row(
              children: [
                AvatarInitial(
                  initial: appState.userName.trim().isNotEmpty
                      ? appState.userName.trim().split(' ').take(2).map((w) => w[0].toUpperCase()).join()
                      : 'M',
                  size: 42,
                  online: appState.mitraIsOnline,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              appState.userName.isNotEmpty ? appState.userName : 'Mitra Driver',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.verified_rounded,
                            color: AppColors.navBarActiveIcon,
                            size: 15,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        appState.mitraInstructorCode.isNotEmpty
                            ? '${appState.mitraInstructorCode}${appState.mitraReviews > 0 ? ' · ★ ${appState.mitraRating.toStringAsFixed(1)} (${appState.mitraReviews})' : ''} - ${appState.mitraCarInfo}'
                            : '${appState.mitraReviews > 0 ? '★ ${appState.mitraRating.toStringAsFixed(1)} (${appState.mitraReviews}) - ' : ''}${appState.mitraCarInfo}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                      ),
                      if (!isVerifiedInstructor) ...[
                        const SizedBox(height: 2),
                        const Text(
                          'Menunggu verifikasi Admin LPK',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.navBarActiveIcon,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    appState.mitraIsOnline
                        ? Icons.sensors_rounded
                        : Icons.power_settings_new_rounded,
                    color: appState.mitraIsOnline
                        ? AppColors.navBarActiveIcon
                        : Colors.white70,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: appState.mitraIsOnline,
                      activeThumbColor: AppColors.primary,
                      activeTrackColor: AppColors.navBarActiveIcon,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: appState.toggleMitraOnline,
                    ),
                    Text(
                      appState.mitraIsOnline ? 'Online' : 'Offline',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (appState.activeMitraSanctionNote != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.danger.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.gpp_bad_rounded, color: AppColors.danger, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Sanksi & Penahanan Dana Aktif',
                          style: TextStyle(
                            color: AppColors.danger,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          appState.activeMitraSanctionNote!,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          Row(
            children: [
              _miniMetric('Saldo Siap Cair', formatRupiah(appState.mitraWalletBalance), AppColors.emerald, Icons.account_balance_wallet_rounded),
              const SizedBox(width: 10),
              _miniMetric(
                appState.mitraEscrowBalance > 0 ? 'Dana Ditahan' : 'Bagi Hasil',
                appState.mitraEscrowBalance > 0 ? formatRupiah(appState.mitraEscrowBalance) : '${appState.mitraSplitPercent}% / Kursus',
                appState.mitraEscrowBalance > 0 ? AppColors.amber : AppColors.primary,
                appState.mitraEscrowBalance > 0 ? Icons.lock_clock_rounded : Icons.pie_chart_rounded,
              ),
            ],
          ),

          const SizedBox(height: 12),
          _buildMitraRadarCard(appState, isVerifiedInstructor),

          const SizedBox(height: 16),

          Row(
            children: [
              Icon(Icons.notifications_active_rounded, color: pendingOrders.isNotEmpty ? AppColors.primary : AppColors.textMuted, size: 18),
              const SizedBox(width: 6),
              Text(
                'Order Masuk (${pendingOrders.length})',
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (!appState.mitraIsOnline)
            const GlassCard(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'Status Anda sedang offline.\nAktifkan status online di atas untuk menerima order siswa.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ),
            )
          else if (pendingOrders.isEmpty)
            const GlassCard(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'Belum ada order baru saat ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ),
            )
          else
            ...pendingOrders.map((order) => _buildIncomingOrderCard(context, order)),

          const SizedBox(height: 18),

          const Text('Order Aktif & Eksekusi Lapangan', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),

          if (activeTrips.isEmpty)
            const GlassCard(
              padding: EdgeInsets.all(18),
              child: Center(
                child: Text('Tidak ada sesi berjalan saat ini.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ),
            )
          else
            ...activeTrips.map((trip) => _buildActiveTripCard(context, trip)),
        ],
      ),
    ),
  );
  }

  Widget _buildMitraRadarCard(AppState appState, bool isVerifiedInstructor) {
    final activeOnRadar = appState.mitraIsOnline && isVerifiedInstructor;
    final areaLabel = appState.mitraServiceAreas.isNotEmpty
        ? appState.mitraServiceAreas.first
        : 'Purwokerto Utara';

    return GlassCard(
      padding: const EdgeInsets.all(14),
      highlight: activeOnRadar,
      highlightColor: AppColors.emerald,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.radar_rounded,
                color: activeOnRadar ? AppColors.emerald : AppColors.textMuted,
                size: 18,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Radar Siaran Mitra',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              StatusPill(
                label: activeOnRadar
                    ? 'Aktif di Radar Siswa'
                    : isVerifiedInstructor
                        ? 'Radar Nonaktif'
                        : 'Menunggu Verifikasi',
                color: activeOnRadar ? AppColors.emerald : AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 112,
            width: double.infinity,
            decoration: BoxDecoration(
              color: activeOnRadar ? const Color(0xFFECFDF5) : AppColors.backgroundAlt,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: activeOnRadar
                    ? AppColors.emerald.withValues(alpha: 0.35)
                    : AppColors.borderSubtle,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: CustomPaint(
                painter: _StaticMitraRadarPainter(active: activeOnRadar),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: activeOnRadar ? AppColors.emerald : const Color(0xFF57534E),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.14),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.directions_car_rounded, color: Colors.white, size: 14),
                            const SizedBox(width: 5),
                            Text(
                              appState.userName.isNotEmpty ? appState.userName : 'Mitra Driver',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          activeOnRadar
                              ? '$areaLabel · Radius ${appState.mitraServiceRadius.toInt()} km'
                              : 'Aktifkan Online agar tampil di Radar Siswa',
                          style: TextStyle(
                            color: activeOnRadar ? AppColors.emerald : AppColors.textSecondary,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniMetric(String label, String val, Color color, IconData icon) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
                  Text(
                    val,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomingOrderCard(BuildContext context, BookingOrder order) {
    return GlassCard(
      highlight: true,
      highlightColor: AppColors.primary,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: StatusPill(
                  label: order.serviceCategory.label,
                  color: order.serviceCategory == ServiceCategory.certificationTest
                      ? AppColors.amber
                      : AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '+${formatRupiah(order.mitraEarning)}',
                style: const TextStyle(color: AppColors.emerald, fontWeight: FontWeight.w900, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(order.studentName, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          InfoRow(icon: Icons.location_on_rounded, label: 'Jemput', value: order.pickupAddress),
          if (order.destinationAddress.isNotEmpty)
            InfoRow(icon: Icons.flag_outlined, label: 'Tujuan', value: order.destinationAddress),
          InfoRow(icon: Icons.school_rounded, label: 'Layanan', value: '${order.packageName} (${order.transmission})'),
          InfoRow(icon: Icons.schedule_rounded, label: 'Jadwal', value: '${order.date.day}/${order.date.month}/${order.date.year} (${order.timeSlot})'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: NeonButton(
                  label: 'Terima Order',
                  icon: Icons.check_circle_rounded,
                  color: AppColors.emerald,
                  onPressed: () {
                    appState.updateOrderStage(order.id, TripStage.accepted);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Order ${order.studentName} diterima.'),
                        backgroundColor: AppColors.emerald,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: NeonButton(
                  label: 'Tolak',
                  outlined: true,
                  color: AppColors.textSecondary,
                  onPressed: () => appState.updateOrderStage(order.id, TripStage.rejected),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTripCard(BuildContext context, BookingOrder trip) {
    String actionLabel;
    TripStage nextStage;
    Color actionColor;
    String statusBadge;

    switch (trip.stage) {
      case TripStage.accepted:
        statusBadge = 'SIAP BERANGKAT';
        actionLabel = 'Berangkat ke Lokasi Siswa';
        nextStage = TripStage.onTheWay;
        actionColor = AppColors.primary;
        break;
      case TripStage.onTheWay:
        statusBadge = 'MENUJU LOKASI (${trip.distanceKm} KM)';
        actionLabel = 'Saya Sudah Tiba di Lokasi';
        nextStage = TripStage.arrived;
        actionColor = AppColors.amber;
        break;
      case TripStage.arrived:
        statusBadge = 'TIBA DI TITIK JEMPUT';
        actionLabel = 'Mulai Sesi Pelatihan (2 Jam)';
        nextStage = TripStage.training;
        actionColor = AppColors.purple;
        break;
      default:
        statusBadge = 'SEDANG MELATIH • AKTIF';
        actionLabel = 'Selesai Latihan & Isi Nilai';
        nextStage = TripStage.completed;
        actionColor = AppColors.emerald;
    }

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill(label: statusBadge, color: actionColor, icon: Icons.directions_car_rounded),
              const Spacer(),
              Text(trip.id, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${trip.studentName} • Sesi #${trip.sessionIndex}',
            style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(height: 4),
          InfoRow(icon: Icons.location_on_rounded, label: 'Alamat Siswa', value: trip.pickupAddress),
          InfoRow(icon: Icons.access_time_rounded, label: 'Slot', value: trip.timeSlot),
          InfoRow(icon: Icons.payments_rounded, label: 'Insentif Cair Setelah Sesi', value: formatRupiah(trip.mitraEarning), valueColor: AppColors.emerald),
          if (trip.stage == TripStage.accepted || trip.stage == TripStage.onTheWay) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: NeonButton(
                    label: 'Update GPS Live',
                    icon: Icons.my_location_rounded,
                    outlined: true,
                    color: AppColors.primary,
                    onPressed: () async {
                      final gps = await gmaps.getBrowserGpsPosition();
                      final lat = gps?.lat ??
                          (trip.driverLat + (trip.pickupLat - trip.driverLat) * 0.4);
                      final lng = gps?.lng ??
                          (trip.driverLng + (trip.pickupLng - trip.driverLng) * 0.4);
                      appState.updateOrderDriverLocation(
                        orderId: trip.id,
                        lat: lat,
                        lng: lng,
                        trackingNote: trip.stage == TripStage.onTheWay
                            ? 'Mitra bergerak mendekati lokasi siswa'
                            : 'Posisi awal mitra disinkronkan',
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Lokasi live dikirim ke aplikasi siswa.'),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: NeonButton(
                    label: 'Buka Rute Maps',
                    icon: Icons.map_rounded,
                    outlined: true,
                    color: AppColors.emerald,
                    onPressed: () {
                      gmaps.openGoogleDirections(
                        fromLat: trip.driverLat,
                        fromLng: trip.driverLng,
                        toLat: trip.pickupLat,
                        toLng: trip.pickupLng,
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          NeonButton(
            label: actionLabel,
            icon: nextStage == TripStage.completed ? Icons.assignment_turned_in_rounded : Icons.navigation_rounded,
            color: actionColor,
            width: double.infinity,
            onPressed: () {
              appState.updateOrderStage(trip.id, nextStage);
              if (nextStage == TripStage.completed) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Sesi selesai! Laporan dikirim ke Admin LPK sebelum pencairan ${formatRupiah(trip.mitraEarning)}.',
                    ),
                    backgroundColor: AppColors.amber,
                  ),
                );
                onGoToEval();
              }
            },
          ),
        ],
      ),
    );
  }
}

class _StaticMitraRadarPainter extends CustomPainter {
  final bool active;

  const _StaticMitraRadarPainter({required this.active});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = (active ? AppColors.emerald : AppColors.textMuted).withValues(alpha: active ? 0.22 : 0.14);

    for (final r in [22.0, 42.0, 62.0]) {
      canvas.drawCircle(center, r, ringPaint);
    }
    canvas.drawLine(Offset(0, center.dy), Offset(size.width, center.dy), ringPaint);
    canvas.drawLine(Offset(center.dx, 0), Offset(center.dx, size.height), ringPaint);
  }

  @override
  bool shouldRepaint(covariant _StaticMitraRadarPainter oldDelegate) => oldDelegate.active != active;
}

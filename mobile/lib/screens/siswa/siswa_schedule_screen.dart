import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/live_tracking_map.dart';

class SiswaScheduleScreen extends StatefulWidget {
  final AppState appState;
  final VoidCallback onBookMore;

  const SiswaScheduleScreen({
    super.key,
    required this.appState,
    required this.onBookMore,
  });

  @override
  State<SiswaScheduleScreen> createState() => _SiswaScheduleScreenState();
}

class _SiswaScheduleScreenState extends State<SiswaScheduleScreen> {
  AppState get appState => widget.appState;
  VoidCallback get onBookMore => widget.onBookMore;

  @override
  void initState() {
    super.initState();
    unawaited(appState.refreshSync());
  }

  String _stageText(TripStage stage) {
    switch (stage) {
      case TripStage.pending:
        return 'Menunggu Konfirmasi Mitra';
      case TripStage.accepted:
        return 'Terjadwal & Dikonfirmasi';
      case TripStage.onTheWay:
        return 'Mitra Menuju Lokasimu';
      case TripStage.arrived:
        return 'Mitra Tiba di Titik Jemput';
      case TripStage.training:
        return 'Sesi Latihan Berlangsung';
      case TripStage.completed:
        return 'Sesi Selesai';
      case TripStage.rejected:
        return 'Dialihkan ke Mitra Lain';
    }
  }

  Color _stageColor(TripStage stage) {
    switch (stage) {
      case TripStage.pending:
        return AppColors.amber;
      case TripStage.accepted:
        return AppColors.primary;
      case TripStage.onTheWay:
      case TripStage.arrived:
        return AppColors.primaryLight;
      case TripStage.training:
        return AppColors.purple;
      case TripStage.completed:
        return AppColors.emerald;
      case TripStage.rejected:
        return AppColors.textMuted;
    }
  }

  int _stageStepIndex(TripStage stage) {
    switch (stage) {
      case TripStage.pending:
        return 0;
      case TripStage.accepted:
        return 1;
      case TripStage.onTheWay:
        return 2;
      case TripStage.arrived:
      case TripStage.training:
        return 3;
      case TripStage.completed:
        return 4;
      case TripStage.rejected:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeOrders = appState.orders.where((o) => o.stage != TripStage.completed && o.stage != TripStage.rejected).toList();
    final pastOrders = appState.orders.where((o) => o.stage == TripStage.completed || o.stage == TripStage.rejected).toList();

    return RefreshIndicator(
      onRefresh: appState.refreshSync,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (activeOrders.isNotEmpty) ...[
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Order & Tracking Langsung',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => appState.refreshSync(),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.sync_rounded, size: 14, color: AppColors.primary),
                        SizedBox(width: 4),
                        Text(
                          'Segarkan',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...activeOrders.map((order) => _buildActiveCard(context, order)),
            ] else
            GlassCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  const Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 42),
                  const SizedBox(height: 10),
                  const Text('Belum Ada Sesi Aktif', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 4),
                  const Text('Cari mitra instruktur terdekat dan booking jadwal latihanmu sekarang.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 14),
                  NeonButton(label: 'Cari Instruktur Terdekat', icon: Icons.radar_rounded, onPressed: onBookMore),
                ],
              ),
            ),

          const SizedBox(height: 16),
          const Text('Riwayat Pertemuan', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          if (pastOrders.isEmpty)
              const GlassCard(
                padding: EdgeInsets.all(18),
                child: Center(
                  child: Text(
                    'Belum ada riwayat pertemuan. Riwayat akan tercatat otomatis setelah sesi selesai.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ),
              )
          else
            ...pastOrders.map((order) => GlassCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.emerald.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.check_circle_rounded, color: AppColors.emerald, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sesi #${order.sessionIndex}/${order.totalSessions} • ${order.packageName}',
                                style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 13),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${order.instructorName} • ${order.timeSlot}',
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        StatusPill(label: _stageText(order.stage), color: _stageColor(order.stage)),
                      ],
                    ),
                    if (order.stage == TripStage.completed) ...[
                      const SizedBox(height: 10),
                      if (order.studentRating == null)
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            key: ValueKey('rate-order-${order.id}'),
                            onPressed: () => _openRatingDialog(context, order),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.amber,
                              side: BorderSide(color: AppColors.amber.withValues(alpha: 0.55)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(Icons.star_rounded, size: 17),
                            label: const Text(
                              'Beri Rating Pelatih',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ),
                        )
                      else
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, color: AppColors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'Penilaian Anda: ${order.studentRating}/5 bintang',
                              style: const TextStyle(
                                color: AppColors.amber,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ],
                ),
              )),
        ],
      ),
    ),
    );
  }

  Widget _buildActiveCard(BuildContext context, BookingOrder order) {
    final step = _stageStepIndex(order.stage);
    const stepLabels = ['Order', 'Siap', 'Otw', 'Latihan', 'Selesai'];

    return GlassCard(
      highlight: true,
      highlightColor: _stageColor(order.stage),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(order.id, style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: StatusPill(label: _stageText(order.stage), color: _stageColor(order.stage)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${order.packageName} (Sesi ${order.sessionIndex}/${order.totalSessions})',
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            '${order.instructorName} • ${order.carInfo} (${order.transmission})',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 12),

          Row(
            children: List.generate(stepLabels.length, (i) {
              final reached = i <= step;
              return Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (i > 0)
                          Expanded(
                            child: Container(
                              height: 2,
                              color: reached ? AppColors.emerald : AppColors.borderSubtle,
                            ),
                          ),
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: reached ? AppColors.emerald : Colors.white,
                            border: Border.all(
                              color: reached ? AppColors.emerald : AppColors.borderSubtle,
                            ),
                          ),
                          child: reached
                              ? const Icon(Icons.check, size: 11, color: Colors.white)
                              : null,
                        ),
                        if (i < stepLabels.length - 1)
                          Expanded(
                            child: Container(
                              height: 2,
                              color: i < step ? AppColors.emerald : AppColors.borderSubtle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stepLabels[i],
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: reached ? FontWeight.w800 : FontWeight.w500,
                        color: reached ? AppColors.textPrimary : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),

          const SizedBox(height: 12),
          LiveTrackingMap(
            order: order,
            onRefresh: appState.refreshSync,
          ),

          const SizedBox(height: 12),
          InfoRow(icon: Icons.location_on_rounded, label: 'Titik Jemput', value: order.pickupAddress),
          if (order.destinationAddress.isNotEmpty)
            InfoRow(icon: Icons.flag_outlined, label: 'Tujuan', value: order.destinationAddress),
          InfoRow(icon: Icons.access_time_rounded, label: 'Waktu', value: '${order.date.day}/${order.date.month}/${order.date.year} (${order.timeSlot})'),
          if (order.scheduledSessions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.backgroundAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.event_note_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Rencana Jadwal (${order.scheduledSessions.length} sesi)',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        'Ubah: ${order.remainingReschedules}/${BookingOrder.maxReschedules}',
                        style: TextStyle(
                          color: order.remainingReschedules > 0
                              ? AppColors.primary
                              : AppColors.textMuted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ...order.scheduledSessions.take(3).map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        'Sesi #${s.sessionNumber}: ${s.date.day}/${s.date.month}/${s.date.year} • ${s.timeSlot} (${s.area})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                  ),
                  if (order.scheduledSessions.length > 3)
                    Text(
                      '+${order.scheduledSessions.length - 3} sesi lainnya terjadwal',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: ValueKey('reschedule-order-${order.id}'),
                onPressed: order.remainingReschedules > 0
                    ? () => _openRescheduleDialog(context, order)
                    : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: BorderSide(
                    color: order.remainingReschedules > 0
                        ? AppColors.primary.withValues(alpha: 0.55)
                        : AppColors.borderSubtle,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.edit_calendar_rounded, size: 16),
                label: Text(
                  order.remainingReschedules > 0
                      ? 'Ubah Jadwal (Sisa ${order.remainingReschedules}/${BookingOrder.maxReschedules}x)'
                      : 'Batas Ubah Jadwal Tercapai (${BookingOrder.maxReschedules}/${BookingOrder.maxReschedules})',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: NeonButton(
                  label: 'Chat WA Mitra',
                  icon: Icons.chat_rounded,
                  color: AppColors.emerald,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Menghubungi ${order.instructorName} via WhatsApp.'),
                        backgroundColor: AppColors.emerald,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NeonButton(
                  label: 'Kendala',
                  icon: Icons.report_gmailerrorred_rounded,
                  outlined: true,
                  color: AppColors.danger,
                  onPressed: () => _openComplaintDialog(context, order),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openRescheduleDialog(BuildContext context, BookingOrder order) {
    final sessions = order.scheduledSessions.isNotEmpty
        ? order.scheduledSessions
        : [
            PlannedSession(
              sessionNumber: 1,
              date: order.date,
              timeSlot: order.timeSlot,
              area: appState.studentLocation,
            ),
          ];
    const slots = [
      '08:00 - 10:00 WIB',
      '10:30 - 12:30 WIB',
      '13:30 - 15:30 WIB',
      '16:00 - 18:00 WIB',
    ];
    final areas = appState.serviceAreas
        .where((a) => a.active)
        .map((a) => a.name)
        .toList();

    int selectedSessionIdx = 0;
    DateTime pickedDate = sessions.first.date;
    String pickedSlot = slots.contains(sessions.first.timeSlot)
        ? sessions.first.timeSlot
        : slots.first;
    String pickedArea = areas.contains(sessions.first.area)
        ? sessions.first.area
        : (areas.isNotEmpty ? areas.first : 'Purwokerto Utara');
    String? errorMsg;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'Ubah Jadwal Latihan',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sisa hak ubah jadwal: ${order.remainingReschedules} dari ${BookingOrder.maxReschedules} kali (maks. 2 sesi/hari).',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  initialValue: selectedSessionIdx,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Pilih Sesi'),
                  items: List.generate(
                    sessions.length,
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text(
                        'Sesi #${sessions[i].sessionNumber} (${sessions[i].date.day}/${sessions[i].date.month})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  onChanged: (v) {
                    if (v == null) return;
                    setDialogState(() {
                      selectedSessionIdx = v;
                      pickedDate = sessions[v].date;
                      pickedSlot = slots.contains(sessions[v].timeSlot)
                          ? sessions[v].timeSlot
                          : slots.first;
                      pickedArea = areas.contains(sessions[v].area)
                          ? sessions[v].area
                          : pickedArea;
                      errorMsg = null;
                    });
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tanggal: ${pickedDate.day}/${pickedDate.month}/${pickedDate.year}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: pickedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 120)),
                        );
                        if (picked != null) {
                          setDialogState(() {
                            pickedDate = picked;
                            errorMsg = null;
                          });
                        }
                      },
                      child: const Text('Ganti Tgl'),
                    ),
                  ],
                ),
                DropdownButtonFormField<String>(
                  initialValue: pickedSlot,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Jam Latihan'),
                  items: slots
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setDialogState(() {
                        pickedSlot = v;
                        errorMsg = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: pickedArea,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Lokasi / Area'),
                  items: areas
                      .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => pickedArea = v);
                  },
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorMsg!,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              key: const ValueKey('reschedule-submit-btn'),
              onPressed: () {
                final err = appState.rescheduleOrderSession(
                  orderId: order.id,
                  sessionIndex: selectedSessionIdx,
                  newDate: pickedDate,
                  newTimeSlot: pickedSlot,
                  newArea: pickedArea,
                );
                if (err != null) {
                  setDialogState(() => errorMsg = err);
                  return;
                }
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Jadwal latihan berhasil diperbarui!'),
                    backgroundColor: AppColors.emerald,
                  ),
                );
              },
              child: const Text('Simpan Jadwal'),
            ),
          ],
        ),
      ),
    );
  }

  void _openComplaintDialog(BuildContext context, BookingOrder order) {
    final msgCtrl = TextEditingController();
    String category = 'Keterlambatan / Jadwal';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Laporkan Kendala ke LPK', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: ['Keterlambatan / Jadwal', 'Sikap Instruktur', 'Kondisi Kendaraan'].map((c) {
                  return ChoiceChip(
                    label: Text(c, style: const TextStyle(fontSize: 11)),
                    selected: category == c,
                    selectedColor: AppColors.primary.withValues(alpha: 0.14),
                    onSelected: (_) => setDialogState(() => category = c),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: msgCtrl,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Jelaskan kendala secara singkat'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                if (msgCtrl.text.trim().isEmpty) return;
                appState.submitComplaint(
                  targetName: order.instructorName,
                  category: category,
                  message: msgCtrl.text.trim(),
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Laporan dikirim ke Admin LPK.'),
                    backgroundColor: AppColors.emerald,
                  ),
                );
              },
              child: const Text('Kirim'),
            ),
          ],
        ),
      ),
    );
  }

  void _openRatingDialog(BuildContext context, BookingOrder order) {
    int stars = 5;
    String conductLabel = 'Baik & Profesional';
    final commentCtrl = TextEditingController();
    const conductOptions = [
      'Baik & Profesional',
      'Sikap Buruk / Kasar',
      'Mesum / Pelecehan Seksual',
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final isFlagged =
              stars <= 2 || conductLabel != 'Baik & Profesional';
          return AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text(
              'Nilai Pelatih ${order.instructorName}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Penilaian Anda menjadi acuan Admin LPK sebelum mencairkan dana ke instruktur.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (idx) {
                      final val = idx + 1;
                      return IconButton(
                        key: ValueKey('rate-star-$val'),
                        onPressed: () => setDialogState(() => stars = val),
                        icon: Icon(
                          val <= stars ? Icons.star_rounded : Icons.star_border_rounded,
                          color: AppColors.amber,
                          size: 30,
                        ),
                      );
                    }),
                  ),
                  Center(
                    child: Text(
                      '$stars / 5 Bintang',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Sikap & Keamanan Instruktur:',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...conductOptions.map((opt) {
                    final active = conductLabel == opt;
                    final isSevere = opt != 'Baik & Profesional';
                    final tint = isSevere ? AppColors.danger : AppColors.emerald;
                    return GestureDetector(
                      key: ValueKey('rate-conduct-$opt'),
                      onTap: () => setDialogState(() {
                        conductLabel = opt;
                        if (opt == 'Mesum / Pelecehan Seksual' && stars > 1) {
                          stars = 1;
                        } else if (opt == 'Sikap Buruk / Kasar' && stars > 2) {
                          stars = 2;
                        }
                      }),
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? tint.withValues(alpha: 0.12)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: active ? tint : AppColors.borderSubtle,
                            width: active ? 1.4 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              active
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 16,
                              color: active ? tint : AppColors.textMuted,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                opt,
                                style: TextStyle(
                                  color: active ? tint : AppColors.textPrimary,
                                  fontSize: 11.5,
                                  fontWeight:
                                      active ? FontWeight.w800 : FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 6),
                  TextField(
                    key: const ValueKey('rate-comment-field'),
                    controller: commentCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Catatan tambahan mengenai perilaku pelatih (opsional)...',
                    ),
                  ),
                  if (isFlagged) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.danger.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Text(
                        'Laporan rating buruk/pelecehan otomatis menahan dana mitra (pending) dan memicu sanksi tegas dari Admin LPK.',
                        style: TextStyle(
                          color: AppColors.danger,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                key: const ValueKey('rate-submit-btn'),
                onPressed: () {
                  appState.rateInstructor(
                    orderId: order.id,
                    stars: stars,
                    conductLabel: conductLabel,
                    comment: commentCtrl.text.trim(),
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isFlagged
                            ? 'Laporan keamanan & rating $stars★ dikirim ke Admin LPK. Dana mitra ditahan untuk sanksi.'
                            : 'Terima kasih! Rating $stars★ dikirim untuk ${order.instructorName}.',
                      ),
                      backgroundColor:
                          isFlagged ? AppColors.danger : AppColors.emerald,
                    ),
                  );
                },
                child: const Text('Kirim Rating'),
              ),
            ],
          );
        },
      ),
    );
  }
}

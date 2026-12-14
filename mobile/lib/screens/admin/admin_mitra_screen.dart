import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class AdminMitraScreen extends StatefulWidget {
  final AppState appState;

  const AdminMitraScreen({super.key, required this.appState});

  @override
  State<AdminMitraScreen> createState() => _AdminMitraScreenState();
}

class _AdminMitraScreenState extends State<AdminMitraScreen> {
  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final completedOrders = appState.orders
        .where((o) => o.stage == TripStage.completed)
        .toList();
    final evaluatedSessions =
        appState.modules.where((m) => m.completed).length;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Konfirmasi Laporan Pelatihan & Pencairan Dana Mitra',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Cairkan dana ke Mitra setelah laporan hasil pelatihan & rating siswa dinyatakan baik. Tahan dana dan beri sanksi bila ada rating buruk atau pelanggaran.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
          ),
          const SizedBox(height: 12),

          if (completedOrders.isEmpty)
            const GlassCard(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Text(
                  'Belum ada laporan sesi pelatihan selesai yang menunggu konfirmasi pencairan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
            )
          else
            ...completedOrders.map((o) {
              final isReleased = o.payoutStatus == PayoutReviewStatus.released;
              final isHeld = o.payoutStatus == PayoutReviewStatus.heldSanction;
              final badRating = (o.studentRating ?? 5) <= 2 ||
                  (o.studentConductLabel.isNotEmpty &&
                      o.studentConductLabel != 'Baik & Profesional');
              final statusColor = isReleased
                  ? AppColors.emerald
                  : isHeld || badRating
                      ? AppColors.danger
                      : AppColors.amber;
              final statusLabel = isReleased
                  ? 'Dicairkan'
                  : isHeld
                      ? 'Ditahan & Sanksi'
                      : 'Menunggu LPK';

              return GlassCard(
                key: ValueKey('lpk-payout-card-${o.id}'),
                highlight: !isReleased,
                highlightColor: statusColor,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${o.id} • ${o.packageName}',
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                '${o.instructorName} -> ${o.studentName}',
                                style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                        StatusPill(label: statusLabel, color: statusColor),
                      ],
                    ),
                    const SizedBox(height: 10),
                    InfoRow(
                      icon: Icons.payments_rounded,
                      label: 'Hak Mitra',
                      value: formatRupiah(o.mitraEarning),
                      valueColor: statusColor,
                    ),
                    InfoRow(
                      icon: Icons.fact_check_rounded,
                      label: 'Laporan Rapor',
                      value: '$evaluatedSessions / ${appState.modules.length} pertemuan dinilai',
                    ),
                    InfoRow(
                      icon: Icons.star_rounded,
                      label: 'Rating & Sikap',
                      value: o.studentRating != null
                          ? '${o.studentRating}★ • ${o.studentConductLabel.isNotEmpty ? o.studentConductLabel : 'Baik & Profesional'}'
                          : 'Belum dinilai siswa',
                      valueColor: badRating ? AppColors.danger : AppColors.textPrimary,
                    ),
                    if (o.lpkReviewNote.isNotEmpty)
                      InfoRow(
                        icon: Icons.gavel_rounded,
                        label: 'Catatan LPK',
                        value: o.lpkReviewNote,
                        valueColor: isHeld ? AppColors.danger : AppColors.textSecondary,
                      ),
                    if (!isReleased) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (!isHeld && !badRating) ...[
                            Expanded(
                              flex: 3,
                              child: NeonButton(
                                key: ValueKey('lpk-approve-payout-${o.id}'),
                                label: 'Konfirmasi & Cairkan',
                                icon: Icons.check_circle_rounded,
                                color: AppColors.emerald,
                                onPressed: () {
                                  appState.confirmLpkPayout(o.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Laporan beres! ${formatRupiah(o.mitraEarning)} langsung dicairkan ke ${o.instructorName}.',
                                      ),
                                      backgroundColor: AppColors.emerald,
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            flex: 2,
                            child: NeonButton(
                              key: ValueKey('lpk-sanction-payout-${o.id}'),
                              label: isHeld ? 'Ubah Sanksi' : 'Tahan & Sanksi',
                              icon: Icons.gpp_bad_rounded,
                              outlined: !isHeld && !badRating,
                              color: AppColors.danger,
                              onPressed: () => _openSanctionDialog(context, o),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            }),

          const SizedBox(height: 16),
          const Text(
            'Seleksi & Verifikasi Mitra',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Verifikasi kelayakan instruktur, terbitkan ID resmi LPK, dan pantau rating dari siswa.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
          ),
          const SizedBox(height: 12),

          if (appState.pendingMitras.isEmpty)
            const GlassCard(
              padding: EdgeInsets.all(18),
              child: Center(
                child: Text(
                  'Belum ada pengajuan mitra baru.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
            )
          else
            ...appState.pendingMitras.map((m) {
              final approved = m.status == 'approved';
              return GlassCard(
                highlight: !approved,
                highlightColor: AppColors.amber,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${m.id} - ${m.area}',
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                m.name,
                                style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
                              ),
                              Text(
                                approved && m.instructorCode.isNotEmpty
                                    ? 'Instruktur Terverifikasi (${m.instructorCode})'
                                    : m.driverBackground,
                                style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        StatusPill(
                          label: approved ? 'Aktif' : 'Menunggu Verifikasi',
                          color: approved ? AppColors.emerald : AppColors.amber,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    InfoRow(icon: Icons.badge_rounded, label: 'SIM', value: m.simType),
                    InfoRow(icon: Icons.directions_car_rounded, label: 'Kendaraan', value: m.carInfo),
                    const InfoRow(icon: Icons.verified_user_rounded, label: 'Rem Ganda & Dokumen', value: 'Siap Uji LPK', valueColor: AppColors.emerald),
                    if (!approved) ...[
                      const SizedBox(height: 12),
                      NeonButton(
                        label: 'Setujui & Aktifkan ke Radar Siswa',
                        icon: Icons.check_circle_rounded,
                        color: AppColors.emerald,
                        width: double.infinity,
                        onPressed: () {
                          appState.approveMitra(m.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${m.name} aktif sebagai instruktur terverifikasi LPK.'),
                              backgroundColor: AppColors.emerald,
                            ),
                          );
                        },
                      ),
                    ] else
                      const Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: Text(
                          'Sudah aktif di radar siswa dan terverifikasi LPK.',
                          style: TextStyle(color: AppColors.emerald, fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                  ],
                ),
              );
            }),

          const SizedBox(height: 14),
          Text(
            'Instruktur Aktif (${appState.instructors.length})',
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (appState.instructors.isEmpty)
            const GlassCard(
              padding: EdgeInsets.all(18),
              child: Center(
                child: Text(
                  'Belum ada instruktur aktif.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
            )
          else
            ...appState.instructors.map((inst) => GlassCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(13),
                  child: Row(
                    children: [
                      AvatarInitial(initial: inst.initial, size: 40, online: inst.isOnline),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(inst.name, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
                            Text(
                              '${inst.instructorCode.isNotEmpty ? '${inst.instructorCode} - ' : ''}${inst.carModel} (${inst.plateNumber})',
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${inst.sessionsCompleted} sesi selesai · ${inst.area}',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
                            ),
                          ],
                        ),
                      ),
                      StatusPill(
                        label: inst.reviews > 0
                            ? '${inst.rating.toStringAsFixed(1)} (${inst.reviews})'
                            : 'Baru',
                        color: AppColors.amber,
                        icon: Icons.star_rounded,
                      ),
                    ],
                  ),
                )),

          const SizedBox(height: 16),
          const Text(
            'Pelatihan Driver Perusahaan',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (appState.corporateRequests.isEmpty)
            const GlassCard(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Text('Belum ada pengajuan pelatihan perusahaan.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ),
            )
          else
            ...appState.corporateRequests.map((req) => GlassCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(req.companyName, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
                            Text('${req.programName} (${req.driverCount} driver)', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
                            Text('Kontak: ${req.contactPhone}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                          ],
                        ),
                      ),
                      if (req.status == 'pending')
                        NeonButton(
                          label: 'Jadwalkan',
                          onPressed: () => appState.updateCorporateRequestStatus(req.id, 'scheduled'),
                        )
                      else
                        StatusPill(label: req.status == 'scheduled' ? 'Terjadwal' : 'Selesai', color: AppColors.emerald),
                    ],
                  ),
                )),

          const SizedBox(height: 16),
          const Text(
            'Laporan Komplain',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (appState.complaints.isEmpty)
            const GlassCard(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Text('Tidak ada komplain masuk.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ),
            )
          else
            ...appState.complaints.map((c) => GlassCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${c.category} (${c.targetName})',
                              style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                          ),
                          StatusPill(
                            label: c.status == 'open' ? 'Terbuka' : 'Selesai',
                            color: c.status == 'open' ? AppColors.danger : AppColors.emerald,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('Dari: ${c.reporterName} - ${c.message}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      if (c.status == 'open') ...[
                        const SizedBox(height: 10),
                        NeonButton(
                          label: 'Tandai Selesai',
                          color: AppColors.emerald,
                          onPressed: () => appState.resolveComplaint(c.id),
                        ),
                      ],
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  void _openSanctionDialog(BuildContext context, BookingOrder order) {
    String selectedAction = 'Dana Ditahan (Pending) • Teguran Resmi';
    final reasonCtrl = TextEditingController(
      text: order.lpkReviewNote.isNotEmpty
          ? order.lpkReviewNote
          : 'Rating/perilaku instruktur tidak memenuhi standar etika LPK.',
    );
    bool suspendRadar = true;
    const actions = [
      'Dana Ditahan (Pending) • Teguran Resmi',
      'Dana Ditahan • Skorsing 14 Hari & Nonaktifkan Radar',
      'Dana Dibekukan • Putus Mitra Permanen (Pelecehan Seksual)',
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(
            'Tahan Dana & Beri Sanksi (${order.instructorName})',
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih tindakan sanksi LPK:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ...actions.map((a) {
                  final sel = selectedAction == a;
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedAction = a),
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: sel
                            ? AppColors.danger.withValues(alpha: 0.10)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: sel ? AppColors.danger : AppColors.borderSubtle,
                          width: sel ? 1.4 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            sel
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 16,
                            color: sel ? AppColors.danger : AppColors.textMuted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              a,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight:
                                    sel ? FontWeight.w800 : FontWeight.w500,
                                color: sel
                                    ? AppColors.danger
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                TextField(
                  controller: reasonCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Alasan Sanksi & Penahanan Dana',
                  ),
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: suspendRadar,
                  activeColor: AppColors.danger,
                  title: const Text(
                    'Nonaktifkan instruktur dari Radar Siswa',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                  onChanged: (v) =>
                      setDialogState(() => suspendRadar = v ?? true),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              key: const ValueKey('lpk-sanction-confirm-btn'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
              onPressed: () {
                widget.appState.sanctionLpkOrder(
                  orderId: order.id,
                  sanctionReason: reasonCtrl.text.trim(),
                  sanctionAction: selectedAction,
                  suspendInstructor: suspendRadar,
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Sanksi diterapkan & pencairan ${order.instructorName} ditahan.',
                    ),
                    backgroundColor: AppColors.danger,
                  ),
                );
              },
              child: const Text('Tahan Dana & Sanksi'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class SiswaReportScreen extends StatefulWidget {
  final AppState appState;

  const SiswaReportScreen({super.key, required this.appState});

  @override
  State<SiswaReportScreen> createState() => _SiswaReportScreenState();
}

class _SiswaReportScreenState extends State<SiswaReportScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.appState.refreshSync());
  }

  @override
  Widget build(BuildContext context) {
    final modules = widget.appState.modules;
    final doneCount = modules.where((m) => m.completed).length;
    final avg = widget.appState.studentAvgScore;
    final certApproved = widget.appState.studentCertApproved;

    return RefreshIndicator(
      onRefresh: widget.appState.refreshSync,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCard(
            highlight: true,
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const Text(
                  'Rapor Evaluasi Mengemudi LPK',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      doneCount > 0 ? avg.toStringAsFixed(1) : '—',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                        height: 1,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 6),
                      child: Text(
                        '/100',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                StatusPill(
                  label: doneCount == 0
                      ? 'Belum Ada Nilai'
                      : avg >= 85
                      ? 'Siap Ujian SIM A'
                      : 'Dalam Proses Latihan',
                  color: doneCount == 0
                      ? AppColors.textMuted
                      : AppColors.emerald,
                  icon: Icons.emoji_events_rounded,
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: doneCount / modules.length,
                    minHeight: 8,
                    backgroundColor: AppColors.borderSubtle,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$doneCount dari ${modules.length} pelatihan selesai',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      '${((doneCount / modules.length) * 100).round()}%',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Pelatihan & Nilai dari Instruktur',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => widget.appState.refreshSync(),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.sync_rounded, size: 15, color: AppColors.primary),
                    SizedBox(width: 4),
                    Text(
                      'Segarkan',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          ...modules.asMap().entries.map((entry) {
            final idx = entry.key;
            final m = entry.value;
            return GlassCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: m.completed
                              ? AppColors.emerald.withValues(alpha: 0.14)
                              : AppColors.backgroundAlt,
                          border: Border.all(
                            color: m.completed
                                ? AppColors.emerald
                                : AppColors.borderSubtle,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: m.completed
                            ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.emerald,
                                size: 18,
                              )
                            : Text(
                                '${idx + 1}',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.title,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            if (m.subtitle.trim().isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Materi: ${m.subtitle}',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (m.score != null)
                        StatusPill(
                          label: '${m.score}',
                          color: AppColors.emerald,
                        )
                      else
                        const StatusPill(
                          label: 'Belum',
                          color: AppColors.textMuted,
                        ),
                    ],
                  ),
                  if ((m.instructorNotes ?? '').trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundAlt,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Catatan Instruktur: ${m.instructorNotes}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),

          const SizedBox(height: 12),

          GlassCard(
            highlight: certApproved,
            highlightColor: AppColors.amber,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.workspace_premium_rounded,
                      color: AppColors.amber,
                      size: 28,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'E-Sertifikat Kelulusan LPK',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            certApproved
                                ? 'Nomor: LPK-IND/2026/SIM-A/0102 • Terverifikasi'
                                : 'Menunggu otorisasi kelulusan Admin LPK',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                NeonButton(
                  label: certApproved
                      ? 'Lihat & Unduh E-Sertifikat'
                      : 'Menunggu Kelulusan Admin LPK',
                  icon: Icons.verified_rounded,
                  color: AppColors.amber,
                  width: double.infinity,
                  onPressed: certApproved
                      ? () => _showCertificateModal(context)
                      : null,
                ),
              ],
            ),
          ),

          if (widget.appState.simCertificates.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'E-Sertifikat Pelatihan Teori SIM',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            ...widget.appState.simCertificates.map((cert) {
              return GlassCard(
                key: ValueKey('rapor-sim-cert-${cert.id}'),
                highlight: true,
                highlightColor: AppColors.emerald,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B2E5E),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(
                            Icons.badge_rounded,
                            color: Color(0xFFF3C64F),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'E-Sertifikat ${cert.simName}',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${cert.certificateNumber} • Skor ${cert.score}/100',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const StatusPill(
                          label: 'LULUS',
                          color: AppColors.emerald,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    InfoRow(
                      icon: Icons.person_rounded,
                      label: 'Peserta',
                      value: cert.participantName,
                    ),
                    InfoRow(
                      icon: Icons.credit_card_rounded,
                      label: 'NIK',
                      value: cert.nik,
                    ),
                    const SizedBox(height: 10),
                    NeonButton(
                      label: 'Buka E-Sertifikat untuk Satpas',
                      icon: Icons.workspace_premium_rounded,
                      color: AppColors.emerald,
                      width: double.infinity,
                      onPressed: () => _showSimCertificateModal(context, cert),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    ),
    );
  }

  void _showSimCertificateModal(BuildContext context, SimExamCertificate cert) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: AppColors.amber.withValues(alpha: 0.55),
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.workspace_premium_rounded,
                color: AppColors.amber,
                size: 48,
              ),
              const SizedBox(height: 6),
              const Text(
                'E-SERTIFIKAT PELATIHAN TEORI SIM',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF0E3B75),
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'LPK CITRA INDOTECH JAYA • TERVERIFIKASI',
                style: TextStyle(color: AppColors.textMuted, fontSize: 10),
              ),
              const Divider(height: 20),
              Text(
                cert.participantName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              StatusPill(
                label: '${cert.simName} • SKOR ${cert.score}/100',
                color: AppColors.emerald,
                icon: Icons.verified_rounded,
              ),
              const SizedBox(height: 12),
              InfoRow(
                icon: Icons.confirmation_number_rounded,
                label: 'Nomor',
                value: cert.certificateNumber,
              ),
              InfoRow(
                icon: Icons.credit_card_rounded,
                label: 'NIK',
                value: cert.nik,
              ),
              InfoRow(
                icon: Icons.location_on_rounded,
                label: 'Alamat',
                value: cert.address,
              ),
              InfoRow(
                icon: Icons.calendar_today_rounded,
                label: 'Terbit',
                value: cert.issuedDateLabel,
              ),
              const SizedBox(height: 10),
              const Text(
                'Bawa dan tunjukkan E-Sertifikat LPK ini saat pengurusan SIM di Satpas Polres.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              NeonButton(
                label: 'Tutup',
                width: double.infinity,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCertificateModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: AppColors.amber.withValues(alpha: 0.45),
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.workspace_premium_rounded,
                color: AppColors.amber,
                size: 52,
              ),
              const SizedBox(height: 8),
              const Text(
                'SERTIFIKAT KOMPETENSI MENGEMUDI',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.amber,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'LPK INDOTECH PURWOKERTO',
                style: TextStyle(color: AppColors.textMuted, fontSize: 10),
              ),
              const Divider(height: 24),
              const Text(
                'Diberikan kepada:',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
              const SizedBox(height: 4),
              Text(
                widget.appState.userName,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Telah dinyatakan LULUS pelatihan mengemudi standar LPK dengan nilai rata-rata ${widget.appState.studentAvgScore.toStringAsFixed(1)}/100 dan direkomendasikan untuk pengajuan SIM A.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.backgroundAlt,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.qr_code_2_rounded,
                      color: AppColors.textPrimary,
                      size: 28,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'No. Reg: LPK-IND/2026/SIM-A/0102',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              NeonButton(
                label: 'Tutup',
                width: double.infinity,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

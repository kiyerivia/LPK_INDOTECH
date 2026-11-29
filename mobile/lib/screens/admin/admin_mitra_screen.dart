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
  final Map<String, InstructorTier> _selectedApprovalTier = {};

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Seleksi & Verifikasi Mitra',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tetapkan level instruktur dan terbitkan ID resmi LPK.',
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
              final chosenTier = _selectedApprovalTier[m.id] ?? InstructorTier.silver;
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
                                    ? '${m.tier.label} (${m.instructorCode})'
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
                      const SizedBox(height: 10),
                      const Text('Level Instruktur:', style: TextStyle(color: AppColors.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children: InstructorTier.values.map((t) {
                          return ChoiceChip(
                            label: Text('${t.label} (${t.roleTitle})', style: const TextStyle(fontSize: 11)),
                            selected: chosenTier == t,
                            selectedColor: AppColors.primary.withValues(alpha: 0.14),
                            onSelected: (_) => setState(() => _selectedApprovalTier[m.id] = t),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      NeonButton(
                        label: 'Setujui & Aktifkan ke Radar Siswa',
                        icon: Icons.check_circle_rounded,
                        color: AppColors.emerald,
                        width: double.infinity,
                        onPressed: () {
                          appState.approveMitra(m.id, tier: chosenTier);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${m.name} aktif sebagai instruktur ${chosenTier.label}.'),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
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
                              ],
                            ),
                          ),
                          StatusPill(label: inst.tier.label, color: AppColors.amber),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: InstructorTier.values.map((t) {
                          final active = inst.tier == t;
                          return ChoiceChip(
                            label: Text(t.label, style: const TextStyle(fontSize: 10.5)),
                            selected: active,
                            selectedColor: AppColors.primary.withValues(alpha: 0.14),
                            onSelected: (_) => appState.setInstructorTier(inst.id, t),
                          );
                        }).toList(),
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
}

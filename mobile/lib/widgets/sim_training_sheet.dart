import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Modal sheet khusus untuk memilih paket persiapan & pendampingan SIM semua golongan (C, A, A Umum, B1, B2).
class SimTrainingSheet extends StatefulWidget {
  final AppState appState;
  final ValueChanged<DrivingPackage> onSelectSimPackage;
  final VoidCallback onOpenReport;

  const SimTrainingSheet({
    super.key,
    required this.appState,
    required this.onSelectSimPackage,
    required this.onOpenReport,
  });

  @override
  State<SimTrainingSheet> createState() => _SimTrainingSheetState();
}

class _SimTrainingSheetState extends State<SimTrainingSheet> {
  late int _selectedIdx;

  List<DrivingPackage> get _simPackages => widget.appState.simPackages;

  @override
  void initState() {
    super.initState();
    final pop = _simPackages.indexWhere((p) => p.isPopular);
    _selectedIdx = pop >= 0 ? pop : 0;
  }

  IconData _iconForPackage(String id) {
    if (id.contains('SIM-C')) return Icons.two_wheeler_rounded;
    if (id.contains('SIM-B')) return Icons.local_shipping_rounded;
    return Icons.directions_car_rounded;
  }

  String _requirementNote(String id) {
    switch (id) {
      case 'PKG-SIM-C':
        return 'Syarat umum: Usia minimal 17 tahun, e-KTP asli & surat keterangan sehat.';
      case 'PKG-SIM-A':
        return 'Syarat umum: Usia minimal 17 tahun, e-KTP asli & lulus tes teori/praktik.';
      case 'PKG-SIM-AU':
        return 'Syarat umum: Memiliki SIM A min. 12 bulan, usia 20+ th & lulus psikotes.';
      case 'PKG-SIM-B1':
        return 'Syarat umum: Memiliki SIM A min. 12 bulan, usia 20+ th & surat kompetensi LPK.';
      case 'PKG-SIM-B2':
        return 'Syarat umum: Memiliki SIM B1/B1 Umum min. 12 bulan & usia minimal 21 tahun.';
      default:
        return 'Dibimbing instruktur LPK Indotech hingga siap ujian teori & praktik Satpas.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _simPackages;
    if (items.isEmpty) return const SizedBox.shrink();
    final safeIdx = _selectedIdx.clamp(0, items.length - 1);
    final selected = items[safeIdx];
    final perSession = (selected.price / selected.sessions).round();

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 12, 8),
              child: Column(
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppColors.borderSubtle,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFF282320),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.badge_rounded, color: Color(0xFFF3C64F), size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Paket Pelatihan SIM',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Semua golongan: SIM C, A, A Umum, B1 & B2',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('sim-sheet-close'),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 22),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

              // Pill selector per golongan SIM (Wrap agar seluruh golongan langsung terlihat)
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: List.generate(items.length, (i) {
                  final pkg = items[i];
                  final active = i == safeIdx;
                  return GestureDetector(
                    key: ValueKey('sim-pill-${pkg.id}'),
                    onTap: () => setState(() => _selectedIdx = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? const Color(0xFF282320) : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: active ? const Color(0xFF282320) : AppColors.borderSubtle,
                        ),
                        boxShadow: active
                            ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.14),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        pkg.name,
                        style: TextStyle(
                          color: active ? const Color(0xFFF3C64F) : AppColors.textPrimary,
                          fontSize: 11.5,
                          fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),

              // Floating spotlight detail card
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                switchInCurve: Curves.easeOutCubic,
                child: Container(
                  key: ValueKey('sim-detail-${selected.id}'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF282320),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF423B36), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: const Color(0xFF3A332F),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              _iconForPackage(selected.id),
                              color: const Color(0xFFF3C64F),
                              size: 19,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selected.name,
                                  style: const TextStyle(
                                    color: Color(0xFFFAF6F0),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  selected.transmissionTag,
                                  style: const TextStyle(
                                    color: Color(0xFFC2B9B0),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3A332F),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              selected.isPopular ? 'Paling Diminati' : selected.durationLabel,
                              style: const TextStyle(
                                color: Color(0xFFF3C64F),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            formatRupiah(selected.price),
                            style: const TextStyle(
                              color: Color(0xFFFAF6F0),
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${selected.durationLabel} (${formatRupiah(perSession)}/sesi)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFC2B9B0),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Divider(height: 1, color: Colors.white.withValues(alpha: 0.14)),
                      const SizedBox(height: 10),
                      Text(
                        selected.description,
                        style: const TextStyle(
                          color: Color(0xFFE6DFD5),
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...selected.features.map(
                        (f) => Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Row(
                            children: [
                              const Icon(Icons.check_rounded, size: 14, color: Color(0xFFF3C64F)),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  f,
                                  style: const TextStyle(
                                    color: Color(0xFFFAF6F0),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _requirementNote(selected.id),
                          style: const TextStyle(
                            color: Color(0xFFC2B9B0),
                            fontSize: 10.5,
                            height: 1.35,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          key: ValueKey('sim-select-cta-${selected.id}'),
                          onPressed: () {
                            Navigator.pop(context);
                            widget.onSelectSimPackage(selected);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF3C64F),
                            foregroundColor: const Color(0xFF1F1D1A),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                          label: Text(
                            'Pilih Paket ${selected.name}',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Daftar ringkas semua golongan agar mudah dibandingkan
              const Text(
                'Bandingkan Semua Golongan SIM',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              ...List.generate(items.length, (i) {
                final pkg = items[i];
                final isSel = i == safeIdx;
                return GestureDetector(
                  onTap: () => setState(() => _selectedIdx = i),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 7),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSel ? const Color(0xFFFAF1DF) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSel ? const Color(0xFFE09A1F) : AppColors.borderSubtle,
                        width: isSel ? 1.4 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _iconForPackage(pkg.id),
                          size: 18,
                          color: isSel ? AppColors.primary : AppColors.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pkg.name,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                ),
                              ),
                              Text(
                                '${pkg.transmissionTag} • ${pkg.durationLabel}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          formatRupiah(pkg.price),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

              const SizedBox(height: 8),
              GlassCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.workspace_premium_rounded, color: AppColors.amber, size: 20),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Sudah ikut latihan? Cek kelayakan ujian & E-Sertifikat LPK Anda di menu Rapor.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onOpenReport();
                      },
                      child: const Text(
                        'Buka Rapor',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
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

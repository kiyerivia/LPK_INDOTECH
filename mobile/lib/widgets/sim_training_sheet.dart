import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Sheet daftar golongan SIM (SIM C, C1, A, A Umum, B1, B1 Umum, B2, B2 Umum).
/// Detail tiap paket hanya muncul dalam pop-up dialog saat pengguna mengetuk paketnya.
class SimTrainingSheet extends StatelessWidget {
  final AppState appState;
  final ValueChanged<DrivingPackage> onSelectSimPackage;
  final VoidCallback onOpenReport;

  const SimTrainingSheet({
    super.key,
    required this.appState,
    required this.onSelectSimPackage,
    required this.onOpenReport,
  });

  static IconData _iconForPackage(String id) {
    if (id.contains('SIM-C')) return Icons.two_wheeler_rounded;
    if (id.contains('SIM-B')) return Icons.local_shipping_rounded;
    return Icons.directions_car_rounded;
  }

  static String _requirementNote(String id) {
    switch (id) {
      case 'PKG-SIM-C':
        return 'Khusus motor ≤ 250 cc • Syarat umum: Usia min. 17 tahun, e-KTP asli & lulus uji teori soal.';
      case 'PKG-SIM-C1':
        return 'Khusus moge > 250 cc • Syarat umum: Memiliki SIM C min. 12 bulan, e-KTP asli & lulus uji teori soal.';
      case 'PKG-SIM-A':
        return 'Mobil penumpang pribadi • Syarat umum: Usia min. 17 tahun, e-KTP asli & lulus uji teori soal.';
      case 'PKG-SIM-AU':
        return 'Angkutan penumpang umum • Syarat umum: Memiliki SIM A min. 12 bulan, usia 20+ th & lulus uji teori soal.';
      case 'PKG-SIM-B1':
        return 'Kendaraan niaga/minibus > 3.500 kg • Syarat: Memiliki SIM A min. 12 bulan, usia 20+ th & E-Sertifikat LPK.';
      case 'PKG-SIM-B1U':
        return 'Bus & angkutan barang umum > 3.500 kg • Syarat: Memiliki SIM B1/A Umum min. 12 bulan & E-Sertifikat LPK.';
      case 'PKG-SIM-B2':
        return 'Alat berat & truk gandeng pribadi • Syarat: Memiliki SIM B1 min. 12 bulan, usia 21+ th & E-Sertifikat LPK.';
      case 'PKG-SIM-B2U':
        return 'Truk berat & kontainer umum • Syarat: Memiliki SIM B2/B1 Umum min. 12 bulan, usia 21+ th & E-Sertifikat LPK.';
      default:
        return 'Fokus latihan & pengerjaan soal teori SIM online hingga terbit E-Sertifikat LPK untuk dibawa ke Satpas.';
    }
  }

  void _showSimDetailPopup(BuildContext context, DrivingPackage selected) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Detail Paket SIM',
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogCtx, _, _) => _SimDetailPopupDialog(
        package: selected,
        icon: _iconForPackage(selected.id),
        requirementNote: _requirementNote(selected.id),
        onStartExam: () {
          Navigator.of(dialogCtx).pop();
          Navigator.of(context).pop();
          onSelectSimPackage(selected);
        },
      ),
      transitionBuilder: (_, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.90, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = appState.simPackages;
    if (items.isEmpty) return const SizedBox.shrink();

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
                          color: const Color(0xFF0B2E5E),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.badge_rounded,
                          color: Color(0xFFF3C64F),
                          size: 22,
                        ),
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
                              'Ketuk golongan SIM untuk melihat detail & daftar uji teori',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('sim-sheet-close'),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textMuted,
                          size: 22,
                        ),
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
                    ...items.map((pkg) {
                      return GestureDetector(
                        key: ValueKey('sim-card-${pkg.id}'),
                        onTap: () => _showSimDetailPopup(context, pkg),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: pkg.isPopular
                                  ? const Color(0xFFE09A1F)
                                  : AppColors.borderSubtle,
                              width: pkg.isPopular ? 1.3 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F1FC),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  _iconForPackage(pkg.id),
                                  size: 20,
                                  color: const Color(0xFF0B2E5E),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            pkg.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                        ),
                                        if (pkg.isPopular) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.amber
                                                  .withValues(alpha: 0.16),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: const Text(
                                              'Populer',
                                              style: TextStyle(
                                                color: Color(0xFF0E3B75),
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      pkg.transmissionTag,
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
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    formatRupiah(pkg.price),
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Lihat Detail',
                                        style: TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 2),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 14,
                                        color: AppColors.textMuted,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 6),
                    GlassCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.workspace_premium_rounded,
                            color: AppColors.amber,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Sudah selesai ujian teori SIM? Buka E-Sertifikat LPK resmi Anda di menu Rapor.',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              onOpenReport();
                            },
                            child: const Text(
                              'Buka Rapor',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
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

class _SimDetailPopupDialog extends StatelessWidget {
  final DrivingPackage package;
  final IconData icon;
  final String requirementNote;
  final VoidCallback onStartExam;

  const _SimDetailPopupDialog({
    required this.package,
    required this.icon,
    required this.requirementNote,
    required this.onStartExam,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 396,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Material(
          color: Colors.transparent,
          child: Container(
            key: ValueKey('sim-detail-${package.id}'),
            margin: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: const Color(0xFF0B2E5E),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF2B6CB0), width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 10, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF16529E),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          icon,
                          color: const Color(0xFFF3C64F),
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              package.name,
                              style: const TextStyle(
                                color: Color(0xFFF8FBFF),
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              package.transmissionTag,
                              style: const TextStyle(
                                color: Color(0xFFBDD4F2),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('sim-detail-close'),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFFBDD4F2),
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),

                // Scrollable Body
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Text(
                              formatRupiah(package.price),
                              style: const TextStyle(
                                color: Color(0xFFF8FBFF),
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF16529E),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                package.durationLabel,
                                style: const TextStyle(
                                  color: Color(0xFFF3C64F),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Divider(
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          package.description,
                          softWrap: true,
                          style: const TextStyle(
                            color: Color(0xFFE6DFD5),
                            fontSize: 12.5,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...package.features.map(
                          (f) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 15,
                                    color: Color(0xFFF3C64F),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    f,
                                    softWrap: true,
                                    style: const TextStyle(
                                      color: Color(0xFFF8FBFF),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      height: 1.35,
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
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            requirementNote,
                            softWrap: true,
                            style: const TextStyle(
                              color: Color(0xFFBDD4F2),
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Footer CTA
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFE6DFD5),
                            side: const BorderSide(color: Color(0xFF2B6CB0)),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          child: const Text(
                            'Tutup',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 4,
                        child: ElevatedButton.icon(
                          key: ValueKey('sim-select-cta-${package.id}'),
                          onPressed: onStartExam,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF3C64F),
                            foregroundColor: const Color(0xFF1F1D1A),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          icon: const Icon(Icons.quiz_rounded, size: 17),
                          label: Text(
                            'Daftar & Uji Teori ${package.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

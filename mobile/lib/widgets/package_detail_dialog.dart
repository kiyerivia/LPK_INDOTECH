import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import 'package_card_deck.dart';

/// Displays an animated floating detail card dialog for a selected driving package
/// without modifying or resetting the underlying screen scroll position.
Future<void> showPackageDetailPopup(
  BuildContext context, {
  required DrivingPackage package,
  required DeckCardPalette palette,
  required bool hasOnlineDriver,
  required VoidCallback onBook,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Detail Paket',
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (ctx, anim, secAnim) => _PackageDetailDialog(
      package: package,
      palette: palette,
      hasOnlineDriver: hasOnlineDriver,
      onBook: onBook,
    ),
    transitionBuilder: (ctx, anim, secAnim, child) {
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

class _PackageDetailDialog extends StatelessWidget {
  final DrivingPackage package;
  final DeckCardPalette palette;
  final bool hasOnlineDriver;
  final VoidCallback onBook;

  const _PackageDetailDialog({
    required this.package,
    required this.palette,
    required this.hasOnlineDriver,
    required this.onBook,
  });

  List<String> _extraCurriculumPoints() {
    switch (package.id) {
      case 'PKG-MAN-BASIC':
      case 'PKG-MAT-BASIC':
        return const [
          'Pengenalan ergonomi kabin, spion, & titik buta kendaraan',
          'Pendampingan penuh di jalur lengang hingga percaya diri',
        ];
      case 'PKG-MAN-REG':
      case 'PKG-MAT-REG':
        return const [
          'Penilaian kontrol kecepatan, jarak aman, & perpindahan lajur',
          'Latihan parkir seri, serong, dan manuver putar balik terarah',
        ];
      case 'PKG-MAN-ADV':
      case 'PKG-MAT-ADV':
        return const [
          'Simulasi antisipasi hazard & efisiensi konsumsi bahan bakar',
          'Evaluasi kesiapan berkendara jarak jauh serta jalan bebas hambatan',
        ];
      case 'PKG-MAN-MAHIR':
      case 'PKG-MAT-MAHIR':
        return const [
          'Evaluasi berkendara malam hari, hujan deras, dan jalur sempit',
          'Rekomendasi kelulusan & bimbingan persiapan ujian SIM A',
        ];
      case 'PKG-COMBO-1':
      case 'PKG-COMBO-2':
        return const [
          'Fleksibel berganti unit Manual (MT) dan Matic (AT) rem ganda',
          'Rekap perkembangan kemampuan untuk kedua jenis transmisi',
        ];
      default:
        return const [
          'Jadwal sesi fleksibel mengikuti waktu luang peserta & instruktur',
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullTitle = package.id.endsWith('BASIC')
        ? '${package.name} / Melancarkan'
        : package.name;
    final perSession = (package.price / package.sessions).round();
    final extraPoints = _extraCurriculumPoints();
    final subtleSurface = palette.dark
        ? Colors.white.withValues(alpha: 0.08)
        : palette.tagBg.withValues(alpha: 0.55);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 396,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: palette.bg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: palette.border, width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.24),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 10, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: palette.tagBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.directions_car_rounded,
                          color: palette.tagInk,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.tagBg,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    package.category.label,
                                    style: TextStyle(
                                      color: palette.tagInk,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (package.isPopular)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.amber.withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'Populer',
                                      style: TextStyle(
                                        color: Color(0xFF0E3B75),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              fullTitle,
                              softWrap: true,
                              style: TextStyle(
                                color: palette.ink,
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${package.durationLabel} • ${package.transmissionTag}',
                              softWrap: true,
                              style: TextStyle(
                                color: palette.muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('detail-popup-close'),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: palette.muted,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),

                // Scrollable Body so text is never clipped on any screen size
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: subtleSurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: palette.border.withValues(alpha: 0.8),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 10,
                                runSpacing: 4,
                                children: [
                                  Text(
                                    formatRupiah(package.price),
                                    style: TextStyle(
                                      color: palette.ink,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    '${formatRupiah(perSession)} / sesi (${package.sessions}x)',
                                    style: TextStyle(
                                      color: palette.tagInk,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Sudah termasuk penjemputan ke lokasi siswa, kendaraan rem ganda standar LPK Indotech, fleksibel hingga 2x/hari & maks. 3x ubah jadwal.',
                                softWrap: true,
                                style: TextStyle(
                                  color: palette.muted,
                                  fontSize: 11,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        Text(
                          'Keterangan Program',
                          style: TextStyle(
                            color: palette.ink,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          package.description,
                          softWrap: true,
                          style: TextStyle(
                            color: palette.muted,
                            fontSize: 12.5,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 14),

                        Text(
                          'Materi & Fasilitas Pelatihan',
                          style: TextStyle(
                            color: palette.ink,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...[...package.features, ...extraPoints].map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    size: 15,
                                    color: palette.tagInk,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item,
                                    softWrap: true,
                                    style: TextStyle(
                                      color: palette.ink,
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
                      ],
                    ),
                  ),
                ),

                // Footer CTA
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: palette.border.withValues(alpha: 0.7)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.ink,
                            side: BorderSide(color: palette.border),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          child: const Text(
                            'Tutup',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 3,
                        child: ElevatedButton.icon(
                          key: ValueKey('detail-book-cta-${package.id}'),
                          onPressed: () {
                            Navigator.of(context).pop();
                            onBook();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: palette.ctaBg,
                            foregroundColor: palette.ctaInk,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          icon: const Icon(Icons.calendar_month_rounded, size: 16),
                          label: const Text(
                            'Atur Jadwal Latihan',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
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

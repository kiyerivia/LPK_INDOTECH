import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/package_card_deck.dart';
import '../../widgets/package_detail_dialog.dart';
import '../../widgets/package_schedule_planner_sheet.dart';
import '../../widgets/sim_theory_flow_sheet.dart';
import '../../widgets/sim_training_sheet.dart';

class SiswaHomeScreen extends StatefulWidget {
  final AppState appState;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenSchedule;
  final VoidCallback onOpenReport;
  final void Function(Instructor instructor, [DrivingPackage? pkg]) onBook;

  const SiswaHomeScreen({
    super.key,
    required this.appState,
    required this.onOpenSearch,
    required this.onOpenSchedule,
    required this.onOpenReport,
    required this.onBook,
  });

  @override
  State<SiswaHomeScreen> createState() => _SiswaHomeScreenState();
}

class _SiswaHomeScreenState extends State<SiswaHomeScreen> {
  PackageCategory _selectedCategory = PackageCategory.manual;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final activeDrivers = appState.instructors
        .where((i) => i.isOnline && !i.isSanctioned)
        .toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    final categoryPackages = appState.packagesByCategory(_selectedCategory);

    return RefreshIndicator(
      onRefresh: appState.refreshSync,
      color: AppColors.primary,
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('siswa-home-scroll'),
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              padding: const EdgeInsets.all(20),
              decoration: AppTheme.matteBanner(
                color: AppColors.primary,
                radius: 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: GestureDetector(
                          onTap: () => _pickArea(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  color: AppColors.navBarActiveIcon,
                                  size: 14,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    appState.studentLocation,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 3),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: Colors.white,
                                  size: 15,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Indotech Drive',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Halo, ${appState.userName.trim().isNotEmpty ? appState.userName.trim().split(' ').first : 'Siswa'}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Belajar Mengemudi di Dekat Anda',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${activeDrivers.length} instruktur terdekat siap jemput ke lokasi.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: widget.onOpenSearch,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        elevation: 2,
                        shadowColor: Colors.black.withValues(alpha: 0.18),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.radar_rounded, size: 18),
                      label: const Text(
                        'Cari Instruktur',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SectionHeader(
              title: 'Instruktur Terdekat',
              actionLabel: 'Lihat Radar',
              onAction: widget.onOpenSearch,
            ),
            if (activeDrivers.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: GlassCard(
                  padding: EdgeInsets.all(18),
                  child: Center(
                    child: Text(
                      'Belum ada instruktur tersedia di area ini.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                height: 184,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: activeDrivers.take(5).length,
                  itemBuilder: (_, idx) {
                    final inst = activeDrivers[idx];
                    return GestureDetector(
                      onTap: () => widget.onBook(inst),
                      child: Container(
                        width: 214,
                        margin: const EdgeInsets.only(
                          right: 12,
                          top: 2,
                          bottom: 6,
                        ),
                        padding: const EdgeInsets.all(14),
                        decoration: AppTheme.glassCard(radius: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                AvatarInitial(
                                  initial: inst.initial,
                                  size: 38,
                                  online: inst.isOnline,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        inst.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        inst.instructorCode.isNotEmpty
                                            ? '${inst.instructorCode} · ${inst.area}'
                                            : inst.area,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${inst.carModel} (${inst.plateNumber})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: AppColors.amber,
                                  size: 13,
                                ),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    inst.reviews > 0
                                        ? '${inst.rating.toStringAsFixed(1)} (${inst.reviews})'
                                        : 'Baru',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${inst.distanceKm} km',
                                  style: const TextStyle(
                                    color: AppColors.emerald,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Rem Ganda',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 10.5,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Pesan',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

            const SectionHeader(title: 'Pilihan Paket'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Row(
                  children:
                      const [
                        PackageCategory.manual,
                        PackageCategory.matic,
                        PackageCategory.combo,
                      ].map((cat) {
                        final active = _selectedCategory == cat;
                        return Expanded(
                          child: GestureDetector(
                            key: ValueKey('cat-tab-${cat.name}'),
                            onTap: () =>
                                setState(() => _selectedCategory = cat),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOutCubic,
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: active
                                    ? const Color(0xFF282320)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                cat.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: active
                                      ? const Color(0xFFF3C64F)
                                      : AppColors.textSecondary,
                                  fontSize: 11.5,
                                  fontWeight: active
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                ),
              ),
            ),

            PackageCardDeck(
              key: ValueKey('deck-${_selectedCategory.name}'),
              packages: categoryPackages,
              onSelectPackage: (pkg) => _openPackageDetail(
                context,
                pkg: pkg,
                pool: categoryPackages,
                activeDrivers: activeDrivers,
              ),
            ),

            const SizedBox(height: 16),

            // Tombol Khusus Paket Pelatihan SIM (Semua Golongan)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                key: const ValueKey('sim-package-cta-button'),
                onTap: () => _openSimSheet(context, activeDrivers),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF282320),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFF423B36)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFF3A332F),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.badge_rounded,
                          color: Color(0xFFF3C64F),
                          size: 23,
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
                                color: Color(0xFFFAF6F0),
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Uji teori soal & E-Sertifikat: SIM C, C1, A, B1, B2',
                              softWrap: true,
                              style: TextStyle(
                                color: Color(0xFFC2B9B0),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3C64F),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Buka SIM',
                              style: TextStyle(
                                color: Color(0xFF1F1D1A),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(width: 3),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: Color(0xFF1F1D1A),
                              size: 13,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 108),
          ],
        ),
      ),
    );
  }

  void _openPackageDetail(
    BuildContext context, {
    required DrivingPackage pkg,
    required List<DrivingPackage> pool,
    required List<Instructor> activeDrivers,
  }) {
    showPackageDetailPopup(
      context,
      package: pkg,
      palette: PackageCardDeck.paletteForPackage(pkg, pool),
      hasOnlineDriver: activeDrivers.isNotEmpty,
      onBook: () => _handlePackageSelected(context, activeDrivers, pkg),
    );
  }

  Future<void> _handlePackageSelected(
    BuildContext context,
    List<Instructor> activeDrivers,
    DrivingPackage pkg,
  ) async {
    final booked = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PackageSchedulePlannerSheet(
        appState: widget.appState,
        package: pkg,
      ),
    );
    if (booked == true && mounted) {
      widget.onOpenSchedule();
    }
  }

  Future<void> _openSimTheoryFlow(
    BuildContext context,
    DrivingPackage simPkg,
  ) async {
    final openReport = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SimTheoryFlowSheet(
        appState: widget.appState,
        simPackage: simPkg,
      ),
    );
    if (openReport == true && mounted) {
      widget.onOpenReport();
    }
  }

  void _openSimSheet(BuildContext context, List<Instructor> activeDrivers) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SimTrainingSheet(
        appState: widget.appState,
        onSelectSimPackage: (pkg) => _openSimTheoryFlow(context, pkg),
        onOpenReport: widget.onOpenReport,
      ),
    );
  }

  void _pickArea(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.72,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: AppColors.borderSubtle,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const Text(
                  'Pilih Area Lokasi',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                ...widget.appState.serviceAreas.where((a) => a.active).map((
                  area,
                ) {
                  final selected = widget.appState.studentLocation == area.name;
                  return ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    leading: Icon(
                      Icons.location_on_rounded,
                      color: selected ? AppColors.primary : AppColors.textMuted,
                    ),
                    title: Text(
                      area.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      '${area.activeDrivers} mitra aktif',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                    trailing: selected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.emerald,
                          )
                        : null,
                    onTap: () {
                      widget.appState.setStudentLocation(area.name);
                      Navigator.pop(ctx);
                    },
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

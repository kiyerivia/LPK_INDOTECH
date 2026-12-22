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
            // Futuristic Elegant Welcome Banner (CIJ Crimson & Gold Theme)
            Container(
              key: const ValueKey('siswa-welcome-banner'),
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryDark,
                    AppColors.primary,
                    AppColors.navBarBg,
                  ],
                ),
                border: Border.all(
                  color: AppColors.navBarActiveIcon.withValues(alpha: 0.45),
                  width: 1.1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.24),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: Stack(
                  children: [
                    Positioned(
                      right: -26,
                      top: -26,
                      child: Container(
                        width: 118,
                        height: 118,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.navBarActiveIcon.withValues(
                                alpha: 0.28,
                              ),
                              AppColors.navBarActiveIcon.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -30,
                      bottom: -34,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.12),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              'Hallo ${appState.userName.trim().isNotEmpty ? appState.userName.trim() : 'Siswa'}, Selamat datang di platform pembelajaran dan pelatihan SIM',
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                height: 1.35,
                                letterSpacing: 0.1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: AppColors.navBarActiveIcon
                                          .withValues(alpha: 0.45),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.public_rounded,
                                        size: 13,
                                        color: AppColors.navBarActiveIcon,
                                      ),
                                      SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          'Kami hadir di seluruh Indonesia.',
                                          softWrap: true,
                                          style: TextStyle(
                                            color: AppColors.navBarActiveIcon,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.15,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SectionHeader(title: 'Pilihan Paket'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: AppTheme.glassCard(radius: 14),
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
                                    ? AppColors.primary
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
                                      ? Colors.white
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
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primaryDark,
                        AppColors.primary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.24),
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
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.badge_rounded,
                          color: AppColors.navBarActiveIcon,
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
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Uji teori soal & E-Sertifikat: SIM C, C1, A, B1, B2',
                              softWrap: true,
                              style: TextStyle(
                                color: Color(0xFFD6E4F7),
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
                          color: AppColors.navBarActiveIcon,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Buka SIM',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(width: 3),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: AppColors.textPrimary,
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

            const SizedBox(height: 8),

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
}

import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/package_card_deck.dart';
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

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final activeDrivers = appState.instructors.where((i) => i.isOnline).toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    final categoryPackages = appState.packagesByCategory(_selectedCategory);

    return RefreshIndicator(
      onRefresh: appState.refreshSync,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            padding: const EdgeInsets.all(20),
            decoration: AppTheme.matteBanner(color: AppColors.primary, radius: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: GestureDetector(
                        onTap: () => _pickArea(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.location_on_rounded, color: AppColors.navBarActiveIcon, size: 14),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  appState.studentLocation,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(width: 3),
                              const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 15),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Indotech Drive',
                        style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Halo, ${appState.userName.trim().isNotEmpty ? appState.userName.trim().split(' ').first : 'Siswa'}',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: 13, fontWeight: FontWeight.w500),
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
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: 12, height: 1.4),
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
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.radar_rounded, size: 18),
                    label: const Text(
                      'Cari Instruktur',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SectionHeader(title: 'Layanan'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _serviceMenu(
                  icon: Icons.directions_car_rounded,
                  label: 'Belajar Setir',
                  onTap: widget.onOpenSearch,
                ),
                const SizedBox(width: 8),
                _serviceMenu(
                  icon: Icons.local_taxi_rounded,
                  label: 'Antar-Jemput',
                  onTap: () => _openRideSheet(context, activeDrivers),
                ),
                const SizedBox(width: 8),
                _serviceMenu(
                  icon: Icons.groups_rounded,
                  label: 'Pelatihan Tim',
                  onTap: () => _openCorporateSheet(context),
                ),
                const SizedBox(width: 8),
                _serviceMenu(
                  icon: Icons.badge_rounded,
                  label: 'Program SIM',
                  onTap: () => _openSimSheet(context, activeDrivers),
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
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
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
                      margin: const EdgeInsets.only(right: 12, top: 2, bottom: 6),
                      padding: const EdgeInsets.all(14),
                      decoration: AppTheme.glassCard(radius: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AvatarInitial(initial: inst.initial, size: 38, online: inst.isOnline),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      inst.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.textPrimary, fontSize: 13),
                                    ),
                                    Text(
                                      inst.instructorCode.isNotEmpty
                                          ? '${inst.tier.label} - ${inst.instructorCode}'
                                          : inst.tier.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: AppColors.amber, fontSize: 10.5, fontWeight: FontWeight.w700),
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
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: AppColors.amber, size: 13),
                              const SizedBox(width: 3),
                              Text('${inst.rating}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 11, fontWeight: FontWeight.w700)),
                              const SizedBox(width: 10),
                              Text(
                                '${inst.distanceKm} km',
                                style: const TextStyle(color: AppColors.emerald, fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Rem Ganda', style: TextStyle(color: AppColors.textMuted, fontSize: 10.5)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Pesan',
                                  style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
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
                children: const [
                  PackageCategory.manual,
                  PackageCategory.matic,
                  PackageCategory.combo,
                ].map((cat) {
                  final active = _selectedCategory == cat;
                  return Expanded(
                    child: GestureDetector(
                      key: ValueKey('cat-tab-${cat.name}'),
                      onTap: () => setState(() => _selectedCategory = cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: active ? const Color(0xFF282320) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          cat.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: active ? const Color(0xFFF3C64F) : AppColors.textSecondary,
                            fontSize: 11.5,
                            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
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
            onSelectPackage: (pkg) => _handlePackageSelected(context, activeDrivers, pkg),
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
                      child: const Icon(Icons.badge_rounded, color: Color(0xFFF3C64F), size: 23),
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
                            'Semua golongan: SIM C, A, A Umum, B1 & B2',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFFC2B9B0),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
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
                          Icon(Icons.arrow_forward_rounded, color: Color(0xFF1F1D1A), size: 13),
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

  Widget _serviceMenu({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: AppTheme.glassCard(radius: 14),
          child: Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primary, size: 19),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handlePackageSelected(
    BuildContext context,
    List<Instructor> activeDrivers,
    DrivingPackage pkg,
  ) {
    if (activeDrivers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Paket ${pkg.name} dipilih. Silakan pilih instruktur yang tersedia.'),
          backgroundColor: AppColors.primary,
        ),
      );
      widget.onOpenSearch();
      return;
    }
    widget.onBook(activeDrivers.first, pkg);
  }

  void _openSimSheet(BuildContext context, List<Instructor> activeDrivers) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SimTrainingSheet(
        appState: widget.appState,
        onSelectSimPackage: (pkg) => _handlePackageSelected(context, activeDrivers, pkg),
        onOpenReport: widget.onOpenReport,
      ),
    );
  }

  void _openRideSheet(BuildContext context, List<Instructor> activeDrivers) {
    if (activeDrivers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada driver aktif di area Anda.'),
          backgroundColor: AppColors.primary,
        ),
      );
      return;
    }

    final pickupCtrl = TextEditingController(
      text: widget.appState.studentAddress.isNotEmpty
          ? widget.appState.studentAddress
          : widget.appState.studentLocation,
    );
    final destCtrl = TextEditingController();
    Instructor selected = activeDrivers.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Antar-Jemput', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('Driver: ${selected.name} (${selected.carModel})', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: pickupCtrl,
                    decoration: const InputDecoration(labelText: 'Lokasi Jemput'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: destCtrl,
                    decoration: const InputDecoration(labelText: 'Tujuan'),
                  ),
                  const SizedBox(height: 12),
                  const InfoRow(icon: Icons.payments_outlined, label: 'Estimasi Tarif', value: 'Rp 35.000'),
                  const SizedBox(height: 14),
                  NeonButton(
                    label: 'Pesan Antar-Jemput',
                    width: double.infinity,
                    onPressed: () {
                      final dest = destCtrl.text.trim();
                      if (dest.isEmpty) return;
                      widget.appState.createBooking(
                        instructor: selected,
                        package: widget.appState.packages.first,
                        date: DateTime.now(),
                        timeSlot: 'Sekarang',
                        transmission: selected.transmissions.first,
                        pickupAddress: pickupCtrl.text.trim().isEmpty
                            ? widget.appState.studentLocation
                            : pickupCtrl.text.trim(),
                        serviceCategory: ServiceCategory.rideTransfer,
                        destinationAddress: dest,
                        customTotalPrice: 35000,
                      );
                      Navigator.pop(ctx);
                      widget.onOpenSchedule();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openCorporateSheet(BuildContext context) {
    final companyCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: widget.appState.userPhone);
    final countCtrl = TextEditingController(text: '20');
    String program = 'Safety Driving';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Pelatihan Driver Perusahaan', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: companyCtrl,
                    decoration: const InputDecoration(labelText: 'Nama Perusahaan / Instansi'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: countCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Jumlah Driver'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Nomor Kontak'),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: ['Safety Driving', 'Driver Logistik'].map((p) {
                      return ChoiceChip(
                        label: Text(p),
                        selected: program == p,
                        selectedColor: AppColors.primary.withValues(alpha: 0.16),
                        onSelected: (_) => setModalState(() => program = p),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  NeonButton(
                    label: 'Kirim Pengajuan',
                    width: double.infinity,
                    onPressed: () {
                      final company = companyCtrl.text.trim();
                      if (company.isEmpty) return;
                      final count = int.tryParse(countCtrl.text.trim()) ?? 20;
                      widget.appState.submitCorporateTraining(
                        companyName: company,
                        contactPhone: phoneCtrl.text.trim().isEmpty ? '-' : phoneCtrl.text.trim(),
                        driverCount: count,
                        programName: program,
                        dateLabel: 'Sesuai jadwal LPK',
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pengajuan pelatihan tim dikirim ke LPK.'),
                          backgroundColor: AppColors.emerald,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _pickArea(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.72),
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
                const Text('Pilih Area Lokasi', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                ...widget.appState.serviceAreas.where((a) => a.active).map((area) {
                  final selected = widget.appState.studentLocation == area.name;
                  return ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    leading: Icon(
                      Icons.location_on_rounded,
                      color: selected ? AppColors.primary : AppColors.textMuted,
                    ),
                    title: Text(area.name, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                    subtitle: Text('${area.activeDrivers} mitra aktif', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                    trailing: selected ? const Icon(Icons.check_circle_rounded, color: AppColors.emerald) : null,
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

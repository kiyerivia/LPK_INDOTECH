import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Multi-step sheet launched directly from a Driving Package detail popup:
///   Step 0: Rencana Jadwal Latihan (N sesi, maks 2x/hari boleh beda lokasi, info maks 3x reschedule)
///   Step 1: Cari & Pilih Instruktur Mitra / LPK Terverifikasi Terdekat
///   Step 2: Ringkasan Booking & Pembayaran Sekaligus
///   Step 3: Konfirmasi Berhasil
class PackageSchedulePlannerSheet extends StatefulWidget {
  final AppState appState;
  final DrivingPackage package;

  const PackageSchedulePlannerSheet({
    super.key,
    required this.appState,
    required this.package,
  });

  @override
  State<PackageSchedulePlannerSheet> createState() =>
      _PackageSchedulePlannerSheetState();
}

class _PackageSchedulePlannerSheetState
    extends State<PackageSchedulePlannerSheet> {
  static const List<String> _timeSlots = [
    '08:00 - 10:00 WIB',
    '10:30 - 12:30 WIB',
    '13:30 - 15:30 WIB',
    '16:00 - 18:00 WIB',
  ];

  static const List<String> _payments = [
    'QRIS Instan',
    'Virtual Account BCA',
    'GoPay / OVO / DANA',
  ];

  static const List<String> _weekdays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  late List<PlannedSession> _sessions;
  late TextEditingController _addressCtrl;
  int _step = 0;
  int _expandedSessionIdx = 0;
  String? _validationError;
  String _paymentMethod = _payments.first;

  // Either an online individual Instructor or a verified LpkBranch
  Instructor? _selectedInstructor;
  LpkBranch? _selectedLpk;

  List<String> get _areaNames {
    final active = widget.appState.serviceAreas
        .where((a) => a.active)
        .map((a) => a.name)
        .toList();
    return active.isNotEmpty
        ? active
        : const [
            'Purwokerto Utara',
            'Purwokerto Timur',
            'Purwokerto Selatan',
            'Purwokerto Barat',
            'Sokaraja',
            'Baturraden',
          ];
  }

  List<Instructor> get _onlineDrivers =>
      widget.appState.instructors.where((i) => i.isOnline).toList()
        ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

  List<LpkBranch> get _verifiedLpks =>
      widget.appState.lpkBranches.where((b) => b.status == 'verified').toList();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final baseDay = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    final defaultArea = widget.appState.studentLocation.isNotEmpty
        ? widget.appState.studentLocation
        : _areaNames.first;
    _sessions = List.generate(
      widget.package.sessions.clamp(1, 30),
      (i) => PlannedSession(
        sessionNumber: i + 1,
        date: baseDay.add(Duration(days: i)),
        timeSlot: _timeSlots.first,
        area: defaultArea,
      ),
    );
    _addressCtrl = TextEditingController(
      text: widget.appState.studentAddress.isNotEmpty
          ? widget.appState.studentAddress
          : defaultArea,
    );

    if (_onlineDrivers.isNotEmpty) {
      _selectedInstructor = _onlineDrivers.first;
    } else if (_verifiedLpks.isNotEmpty) {
      _selectedLpk = _verifiedLpks.first;
    }
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    final dayName = _weekdays[d.weekday - 1];
    final monthName = _months[d.month - 1];
    return '$dayName, ${d.day} $monthName ${d.year}';
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  int _countSessionsOnDate(DateTime date, {int? excludeIndex}) {
    var count = 0;
    for (var i = 0; i < _sessions.length; i++) {
      if (excludeIndex != null && i == excludeIndex) continue;
      if (_isSameDay(_sessions[i].date, date)) count++;
    }
    return count;
  }

  void _updateSession(
    int index, {
    DateTime? date,
    String? timeSlot,
    String? area,
  }) {
    final current = _sessions[index];
    final nextDate = date ?? current.date;
    var nextSlot = timeSlot ?? current.timeSlot;
    final nextArea = area ?? current.area;

    final sameDayOtherCount = _countSessionsOnDate(nextDate, excludeIndex: index);
    if (sameDayOtherCount >= BookingOrder.maxSessionsPerDay) {
      setState(() {
        _validationError =
            'Maksimal ${BookingOrder.maxSessionsPerDay}x latihan di hari yang sama (${_formatDate(nextDate)}).';
      });
      return;
    }

    // Jika user mengganti tanggal ke hari yang sudah terisi 1 sesi pada jam yang sama,
    // otomatis geser ke slot jam kosong lain di tanggal tersebut agar tidak gagal pilih tanggal.
    final slotBusy = _sessions.asMap().entries.any(
          (e) =>
              e.key != index &&
              _isSameDay(e.value.date, nextDate) &&
              e.value.timeSlot == nextSlot,
        );
    if (slotBusy && date != null && timeSlot == null) {
      final freeSlot = _timeSlots.where(
        (sl) => !_sessions.asMap().entries.any(
              (e) =>
                  e.key != index &&
                  _isSameDay(e.value.date, nextDate) &&
                  e.value.timeSlot == sl,
            ),
      );
      if (freeSlot.isNotEmpty) {
        nextSlot = freeSlot.first;
      }
    }

    for (var i = 0; i < _sessions.length; i++) {
      if (i == index) continue;
      if (_isSameDay(_sessions[i].date, nextDate) &&
          _sessions[i].timeSlot == nextSlot) {
        setState(() {
          _validationError =
              'Jam $nextSlot di ${_formatDate(nextDate)} sudah dipilih untuk Sesi #${_sessions[i].sessionNumber}. Pilih jam lain.';
        });
        return;
      }
    }

    setState(() {
      _validationError = null;
      _sessions[index] = current.copyWith(
        date: nextDate,
        timeSlot: nextSlot,
        area: nextArea,
      );
    });
  }

  Instructor _resolveBookingInstructor() {
    if (_selectedInstructor != null) return _selectedInstructor!;
    final lpk = _selectedLpk ??
        (_verifiedLpks.isNotEmpty
            ? _verifiedLpks.first
            : const LpkBranch(
                id: 'LPK-001',
                name: 'LPK Citra Indotech Jaya (HQ)',
                city: 'Purwokerto, Banyumas',
                licenseNumber: 'KEMNAKER/563/LPK-CIJ/2025',
                ownerName: 'Admin LPK CIJ',
                ownerPhone: '0811-2600-0001',
                activeDrivers: 1,
                activeStudents: 0,
                monthlyOmzet: 0,
                status: 'verified',
              ));
    final firstArea =
        _sessions.isNotEmpty ? _sessions.first.area : widget.appState.studentLocation;
    return Instructor(
      id: lpk.id,
      instructorCode: lpk.id,
      name: lpk.name,
      initial: 'LP',
      originDriver: 'LPK Resmi Terverifikasi CIJ',
      carModel: 'Unit Armada Rem Ganda LPK',
      plateNumber: 'LPK-CIJ',
      rating: 4.9,
      reviews: 12,
      distanceKm: 1.5,
      etaMinutes: 6,
      transmissions: const ['Manual', 'Matic'],
      experienceYears: 5,
      sessionsCompleted: 50,
      area: firstArea,
      isOnline: true,
      mapX: 0.5,
      mapY: 0.5,
    );
  }

  void _confirmAndPay() {
    final instructor = _resolveBookingInstructor();
    final firstSession = _sessions.first;
    final detailAddress = _addressCtrl.text.trim().isNotEmpty
        ? _addressCtrl.text.trim()
        : firstSession.area;
    final fullAddress = detailAddress.toLowerCase().contains(
            firstSession.area.toLowerCase(),
          )
        ? detailAddress
        : '${firstSession.area} - $detailAddress';

    widget.appState.createBooking(
      instructor: instructor,
      package: widget.package,
      date: firstSession.date,
      timeSlot: firstSession.timeSlot,
      transmission: widget.package.transmissionTag,
      pickupAddress: fullAddress,
      plannedSessions: List<PlannedSession>.from(_sessions),
    );
    setState(() => _step = 3);
  }

  @override
  Widget build(BuildContext context) {
    final pkg = widget.package;
    final pkgTitle =
        pkg.id.endsWith('BASIC') ? '${pkg.name} / Melancarkan' : pkg.name;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle & Header
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 10, 8),
                child: Column(
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: AppColors.borderSubtle,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.calendar_month_rounded,
                            color: AppColors.primary,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rencana Jadwal • $pkgTitle',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${pkg.durationLabel} • ${pkg.transmissionTag} • ${formatRupiah(pkg.price)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('planner-close-btn'),
                          onPressed: () => Navigator.of(context).pop(false),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    if (_step < 3) ...[
                      const SizedBox(height: 10),
                      _buildStepper(),
                    ],
                  ],
                ),
              ),

              const Divider(height: 1),

              // Body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_step == 0) _buildStepSchedulePlan(),
                      if (_step == 1) _buildStepChooseInstructorOrLpk(),
                      if (_step == 2) _buildStepPaymentReview(),
                      if (_step == 3) _buildStepSuccess(),
                    ],
                  ),
                ),
              ),

              // Footer CTA
              Container(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AppColors.borderSubtle)),
                ),
                child: _step < 3
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_step == 0 && _validationError != null) ...[
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.danger.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.danger.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.warning_amber_rounded,
                                    color: AppColors.danger,
                                    size: 15,
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      _validationError!,
                                      style: const TextStyle(
                                        color: AppColors.danger,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          Row(
                            children: [
                              if (_step > 0) ...[
                                Expanded(
                                  flex: 2,
                                  child: NeonButton(
                                    label: 'Kembali',
                                    outlined: true,
                                    onPressed: () => setState(() => _step--),
                                  ),
                                ),
                                const SizedBox(width: 10),
                              ],
                              Expanded(
                                flex: 3,
                                child: NeonButton(
                                  key: ValueKey(
                                    _step == 0
                                        ? 'planner-find-instructor-cta'
                                        : _step == 1
                                            ? 'planner-to-payment-cta'
                                            : 'planner-pay-confirm-cta',
                                  ),
                                  label: _step == 0
                                      ? 'Cari Instruktur / LPK'
                                      : _step == 1
                                          ? 'Lanjut Pembayaran'
                                          : 'Bayar & Konfirmasi Booking',
                                  icon: _step == 0
                                      ? Icons.person_search_rounded
                                      : _step == 1
                                          ? Icons.payments_rounded
                                          : Icons.lock_rounded,
                                  color: _step == 2
                                      ? AppColors.emerald
                                      : AppColors.primary,
                                  onPressed: () {
                                    if (_step == 0) {
                                      setState(() {
                                        _validationError = null;
                                        _step = 1;
                                      });
                                    } else if (_step == 1) {
                                      setState(() => _step = 2);
                                    } else {
                                      _confirmAndPay();
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : NeonButton(
                        key: const ValueKey('planner-open-schedule-btn'),
                        label: 'Lihat di Jadwal Saya',
                        width: double.infinity,
                        icon: Icons.calendar_month_rounded,
                        onPressed: () => Navigator.of(context).pop(true),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepper() {
    const labels = ['Jadwal Sesi', 'Instruktur / LPK', 'Pembayaran'];
    return Row(
      children: List.generate(labels.length, (i) {
        final active = i == _step;
        final done = i < _step;
        return Expanded(
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done
                      ? AppColors.emerald
                      : active
                          ? AppColors.primary
                          : AppColors.borderSubtle,
                ),
                alignment: Alignment.center,
                child: done
                    ? const Icon(Icons.check, size: 12, color: Colors.white)
                    : Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: active ? Colors.white : AppColors.textMuted,
                        ),
                      ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  labels[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    color: active ? AppColors.textPrimary : AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStepSchedulePlan() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Atur Rencana Jadwal Latihan',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Tentukan hari, tanggal, jam, dan area untuk ${_sessions.length}x latihan. Ketuk tiap sesi untuk ubah jadwal.',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 12),

        // List of planned sessions
        ...List.generate(_sessions.length, (i) {
          final s = _sessions[i];
          final expanded = _expandedSessionIdx == i;
          final sameDayTotal = _countSessionsOnDate(s.date);
          return Container(
            key: ValueKey('planner-session-$i'),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: expanded ? AppColors.primary : AppColors.borderSubtle,
                width: expanded ? 1.4 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(
                    () => _expandedSessionIdx = expanded ? -1 : i,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: expanded
                                ? AppColors.primary
                                : AppColors.backgroundAlt,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${s.sessionNumber}',
                            style: TextStyle(
                              color: expanded
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatDate(s.date),
                                softWrap: true,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${s.timeSlot} • ${s.area}',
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
                        if (sameDayTotal >= 2) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.emerald.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: const Text(
                              '2x/hari',
                              style: TextStyle(
                                color: AppColors.emerald,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(width: 6),
                        Icon(
                          expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.edit_calendar_rounded,
                          size: 18,
                          color: expanded
                              ? AppColors.primary
                              : AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
                if (expanded) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Date row + quick same-day button
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                key: ValueKey('planner-pick-date-$i'),
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: s.date,
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now()
                                        .add(const Duration(days: 120)),
                                  );
                                  if (picked != null) {
                                    _updateSession(i, date: picked);
                                  }
                                },
                                icon: const Icon(
                                  Icons.calendar_today_rounded,
                                  size: 14,
                                ),
                                label: Text(
                                  _formatDate(s.date),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11.5),
                                ),
                              ),
                            ),
                            if (i > 0) ...[
                              const SizedBox(width: 6),
                              OutlinedButton(
                                key: ValueKey('planner-same-day-$i'),
                                onPressed: () {
                                  final prev = _sessions[i - 1];
                                  final altSlot = _timeSlots.firstWhere(
                                    (sl) => sl != prev.timeSlot,
                                    orElse: () => _timeSlots.last,
                                  );
                                  _updateSession(
                                    i,
                                    date: prev.date,
                                    timeSlot: altSlot,
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 10,
                                  ),
                                  side: const BorderSide(
                                    color: AppColors.emerald,
                                  ),
                                  foregroundColor: AppColors.emerald,
                                ),
                                child: Text(
                                  'Gabung Sesi #$i',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Jam Latihan:',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _timeSlots.map((slot) {
                            final active = s.timeSlot == slot;
                            return GestureDetector(
                              key: ValueKey('planner-slot-$i-$slot'),
                              onTap: () => _updateSession(i, timeSlot: slot),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.primary
                                      : AppColors.backgroundAlt,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  slot,
                                  style: TextStyle(
                                    color: active
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Lokasi / Area Latihan:',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _areaNames.map((area) {
                            final active = s.area == area;
                            return GestureDetector(
                              key: ValueKey('planner-area-$i-$area'),
                              onTap: () => _updateSession(i, area: area),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? const Color(0xFF282320)
                                      : AppColors.backgroundAlt,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  area,
                                  style: TextStyle(
                                    color: active
                                        ? const Color(0xFFF3C64F)
                                        : AppColors.textSecondary,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        }),

        const SizedBox(height: 8),
        // Mandatory Rules Box from Video
        Container(
          key: const ValueKey('planner-rules-notice'),
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF1DF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.amber.withValues(alpha: 0.45),
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFF946200),
                    size: 16,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Ketentuan Jadwal Latihan LPK CIJ',
                      style: TextStyle(
                        color: Color(0xFF946200),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6),
              Text(
                '• Setiap hari diperbolehkan latihan maksimal 2 kali (boleh di jam dan area berbeda, misal pagi di Purwokerto & sore di Sokaraja).',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 3),
              Text(
                '• Perubahan jadwal latihan (reschedule) diperbolehkan maksimal 3 kali setelah booking.',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepChooseInstructorOrLpk() {
    final drivers = _onlineDrivers;
    final lpks = _verifiedLpks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pilih Instruktur / LPK Terdekat',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Tersedia untuk jadwal mulai ${_formatDate(_sessions.first.date)} (${_sessions.first.timeSlot}) di ${_sessions.first.area}.',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 14),

        const Text(
          'Alamat / Patokan Jemput Siswa',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          key: const ValueKey('planner-address-field'),
          controller: _addressCtrl,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.location_on_rounded, color: AppColors.primary),
            hintText: 'Contoh: Jl. HR Bunyamin No. 12, dekat UNSOED',
          ),
        ),
        const SizedBox(height: 16),

        const Text(
          'Instruktur Mitra Online Terdekat',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        if (drivers.isEmpty)
          const GlassCard(
            padding: EdgeInsets.all(12),
            child: Text(
              'Belum ada instruktur mandiri yang aktif online pada jam ini. Anda dapat memilih cabang LPK terverifikasi CIJ di bawah.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                height: 1.35,
              ),
            ),
          )
        else
          ...drivers.map((inst) {
            final selected = _selectedInstructor?.id == inst.id;
            return GestureDetector(
              key: ValueKey('planner-driver-${inst.id}'),
              onTap: () => setState(() {
                _selectedInstructor = inst;
                _selectedLpk = null;
              }),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFFFFFDF8) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.borderSubtle,
                    width: selected ? 1.6 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    AvatarInitial(
                      initial: inst.initial,
                      size: 40,
                      online: true,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            inst.name,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '${inst.carModel} (${inst.plateNumber}) • ${inst.area}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${inst.distanceKm} km • ${inst.reviews > 0 ? '★ ${inst.rating.toStringAsFixed(1)} (${inst.reviews})' : 'Pelatih Terverifikasi'}',
                            style: const TextStyle(
                              color: AppColors.emerald,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: selected ? AppColors.primary : AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            );
          }),

        const SizedBox(height: 14),
        const Text(
          'LPK Terdekat (Terverifikasi CIJ)',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        ...lpks.map((lpk) {
          final selected =
              _selectedInstructor == null && _selectedLpk?.id == lpk.id;
          return GestureDetector(
            key: ValueKey('planner-lpk-${lpk.id}'),
            onTap: () => setState(() {
              _selectedInstructor = null;
              _selectedLpk = lpk;
            }),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFFFFFDF8) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.borderSubtle,
                  width: selected ? 1.6 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.verified_rounded,
                      color: AppColors.emerald,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lpk.name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${lpk.city} • ${lpk.licenseNumber}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Terverifikasi CIJ • Penugasan instruktur resmi',
                          style: TextStyle(
                            color: AppColors.emerald,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: selected ? AppColors.primary : AppColors.textMuted,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStepPaymentReview() {
    final instructor = _resolveBookingInstructor();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ringkasan Booking & Pembayaran',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        GlassCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InfoRow(
                icon: Icons.school_rounded,
                label: 'Paket',
                value: '${widget.package.name} (${widget.package.durationLabel})',
              ),
              InfoRow(
                icon: Icons.settings_suggest_rounded,
                label: 'Transmisi',
                value: widget.package.transmissionTag,
              ),
              InfoRow(
                icon: Icons.person_rounded,
                label: 'Instruktur / LPK',
                value: instructor.name,
              ),
              InfoRow(
                icon: Icons.location_on_rounded,
                label: 'Jemput Sesi #1',
                value:
                    '${_sessions.first.area}${_addressCtrl.text.trim().isNotEmpty ? ' • ${_addressCtrl.text.trim()}' : ''}',
              ),
              InfoRow(
                icon: Icons.event_repeat_rounded,
                label: 'Hak Ubah Jadwal',
                value: 'Maksimal 3x reschedule',
                valueColor: AppColors.primary,
              ),
              const Divider(height: 18),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total Pembayaran',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatRupiah(widget.package.price),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        const Text(
          'Ringkasan Rencana Jadwal Sesi',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        GlassCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: _sessions.map((s) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '#${s.sessionNumber}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${_formatDate(s.date)} • ${s.timeSlot}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      s.area,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),

        const Text(
          'Metode Pembayaran',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        ..._payments.map((m) {
          final active = _paymentMethod == m;
          return GestureDetector(
            onTap: () => setState(() => _paymentMethod = m),
            child: Container(
              margin: const EdgeInsets.only(bottom: 7),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: active ? AppColors.emerald : AppColors.borderSubtle,
                  width: active ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    active
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: active ? AppColors.emerald : AppColors.textMuted,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      m,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStepSuccess() {
    final instructor = _resolveBookingInstructor();
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.emerald.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: AppColors.emerald,
            size: 38,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Booking & Pembayaran Berhasil!',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Rencana ${_sessions.length}x latihan paket ${widget.package.name} bersama ${instructor.name} telah terkonfirmasi dan dibayar via $_paymentMethod.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        const StatusPill(
          label: 'Tersedia maks. 3x ubah jadwal di menu Jadwal',
          color: AppColors.primary,
          icon: Icons.event_repeat_rounded,
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

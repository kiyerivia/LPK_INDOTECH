import 'package:flutter/foundation.dart';

enum UserRole { siswa, mitra, admin }

enum AppFlavor { user, mitra, console, portal }

/// 3 jenjang instruktur LPK sesuai standar pelatihan dan rekam jejak.
enum InstructorTier { bronze, silver, gold }

extension InstructorTierInfo on InstructorTier {
  String get label {
    switch (this) {
      case InstructorTier.bronze:
        return 'Bronze';
      case InstructorTier.silver:
        return 'Silver';
      case InstructorTier.gold:
        return 'Gold';
    }
  }

  String get roleTitle {
    switch (this) {
      case InstructorTier.bronze:
        return 'Calon Instruktur';
      case InstructorTier.silver:
        return 'Instruktur';
      case InstructorTier.gold:
        return 'Instruktur Senior';
    }
  }

  String get requirement {
    switch (this) {
      case InstructorTier.bronze:
        return 'Driver aktif + SIM A';
      case InstructorTier.silver:
        return 'Lulus pelatihan LPK';
      case InstructorTier.gold:
        return 'Berpengalaman + rating tinggi';
    }
  }
}

/// Jenis order yang diterima oleh mitra di lapangan.
enum ServiceCategory { drivingCourse, rideTransfer }

extension ServiceCategoryInfo on ServiceCategory {
  String get label {
    switch (this) {
      case ServiceCategory.drivingCourse:
        return 'Belajar Mengemudi';
      case ServiceCategory.rideTransfer:
        return 'Antar-Jemput';
    }
  }
}

class LpkBranch {
  final String id;
  final String name;
  final String city;
  final String licenseNumber;
  final String ownerName;
  final String ownerPhone;
  final int activeDrivers;
  final int activeStudents;
  final int monthlyOmzet;
  final String status; // pending, verified, suspended

  const LpkBranch({
    required this.id,
    required this.name,
    required this.city,
    required this.licenseNumber,
    required this.ownerName,
    required this.ownerPhone,
    required this.activeDrivers,
    required this.activeStudents,
    required this.monthlyOmzet,
    required this.status,
  });

  LpkBranch copyWith({String? status}) {
    return LpkBranch(
      id: id,
      name: name,
      city: city,
      licenseNumber: licenseNumber,
      ownerName: ownerName,
      ownerPhone: ownerPhone,
      activeDrivers: activeDrivers,
      activeStudents: activeStudents,
      monthlyOmzet: monthlyOmzet,
      status: status ?? this.status,
    );
  }
}

enum TripStage {
  pending,
  accepted,
  onTheWay,
  arrived,
  training,
  completed,
  rejected,
}

class Instructor {
  final String id;
  final String instructorCode;
  final InstructorTier tier;
  final String name;
  final String initial;
  final String originDriver;
  final String carModel;
  final String plateNumber;
  final double rating;
  final int reviews;
  final double distanceKm;
  final int etaMinutes;
  final List<String> transmissions;
  final int experienceYears;
  final int sessionsCompleted;
  final String area;
  final bool isOnline;
  final bool dualBrakeVerified;
  final double mapX;
  final double mapY;

  const Instructor({
    required this.id,
    this.instructorCode = '',
    this.tier = InstructorTier.silver,
    required this.name,
    required this.initial,
    required this.originDriver,
    required this.carModel,
    required this.plateNumber,
    required this.rating,
    required this.reviews,
    required this.distanceKm,
    required this.etaMinutes,
    required this.transmissions,
    required this.experienceYears,
    required this.sessionsCompleted,
    required this.area,
    required this.isOnline,
    this.dualBrakeVerified = true,
    required this.mapX,
    required this.mapY,
  });

  Instructor copyWith({
    InstructorTier? tier,
    String? instructorCode,
    bool? isOnline,
  }) {
    return Instructor(
      id: id,
      instructorCode: instructorCode ?? this.instructorCode,
      tier: tier ?? this.tier,
      name: name,
      initial: initial,
      originDriver: originDriver,
      carModel: carModel,
      plateNumber: plateNumber,
      rating: rating,
      reviews: reviews,
      distanceKm: distanceKm,
      etaMinutes: etaMinutes,
      transmissions: transmissions,
      experienceYears: experienceYears,
      sessionsCompleted: sessionsCompleted,
      area: area,
      isOnline: isOnline ?? this.isOnline,
      dualBrakeVerified: dualBrakeVerified,
      mapX: mapX,
      mapY: mapY,
    );
  }
}

class DrivingPackage {
  final String id;
  final String name;
  final String durationLabel;
  final String description;
  final int sessions;
  final int price;
  final List<String> features;
  final bool isPopular;

  const DrivingPackage({
    required this.id,
    required this.name,
    required this.durationLabel,
    required this.description,
    required this.sessions,
    required this.price,
    required this.features,
    this.isPopular = false,
  });

  DrivingPackage copyWith({int? price}) {
    return DrivingPackage(
      id: id,
      name: name,
      durationLabel: durationLabel,
      description: description,
      sessions: sessions,
      price: price ?? this.price,
      features: features,
      isPopular: isPopular,
    );
  }
}

class BookingOrder {
  final String id;
  final ServiceCategory serviceCategory;
  final String studentName;
  final String studentPhone;
  final String pickupAddress;
  final String destinationAddress;
  final double distanceKm;
  final String instructorId;
  final String instructorName;
  final String carInfo;
  final String transmission;
  final String packageName;
  final DateTime date;
  final String timeSlot;
  final int totalPrice;
  final int mitraEarning;
  final int sessionIndex;
  final int totalSessions;
  final TripStage stage;

  const BookingOrder({
    required this.id,
    this.serviceCategory = ServiceCategory.drivingCourse,
    required this.studentName,
    required this.studentPhone,
    required this.pickupAddress,
    this.destinationAddress = '',
    required this.distanceKm,
    required this.instructorId,
    required this.instructorName,
    required this.carInfo,
    required this.transmission,
    required this.packageName,
    required this.date,
    required this.timeSlot,
    required this.totalPrice,
    required this.mitraEarning,
    required this.sessionIndex,
    required this.totalSessions,
    required this.stage,
  });

  BookingOrder copyWith({TripStage? stage}) {
    return BookingOrder(
      id: id,
      serviceCategory: serviceCategory,
      studentName: studentName,
      studentPhone: studentPhone,
      pickupAddress: pickupAddress,
      destinationAddress: destinationAddress,
      distanceKm: distanceKm,
      instructorId: instructorId,
      instructorName: instructorName,
      carInfo: carInfo,
      transmission: transmission,
      packageName: packageName,
      date: date,
      timeSlot: timeSlot,
      totalPrice: totalPrice,
      mitraEarning: mitraEarning,
      sessionIndex: sessionIndex,
      totalSessions: totalSessions,
      stage: stage ?? this.stage,
    );
  }
}

class CurriculumModule {
  final String id;
  final String title;
  final String subtitle;
  final bool completed;
  final int? score;
  final String? instructorNotes;

  const CurriculumModule({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.completed,
    this.score,
    this.instructorNotes,
  });

  CurriculumModule copyWith({
    bool? completed,
    int? score,
    String? instructorNotes,
  }) {
    return CurriculumModule(
      id: id,
      title: title,
      subtitle: subtitle,
      completed: completed ?? this.completed,
      score: score ?? this.score,
      instructorNotes: instructorNotes ?? this.instructorNotes,
    );
  }
}

class PendingMitra {
  final String id;
  final String name;
  final String phone;
  final String driverBackground;
  final String simType;
  final String carInfo;
  final String area;
  final InstructorTier tier;
  final String instructorCode;
  final bool ktpUploaded;
  final bool simUploaded;
  final bool stnkUploaded;
  final bool dualBrakeChecked;
  final bool safetyTrainingPassed;
  final String status; // pending, approved, revision

  const PendingMitra({
    required this.id,
    required this.name,
    required this.phone,
    required this.driverBackground,
    required this.simType,
    required this.carInfo,
    required this.area,
    this.tier = InstructorTier.bronze,
    this.instructorCode = '',
    this.ktpUploaded = true,
    this.simUploaded = true,
    this.stnkUploaded = true,
    this.dualBrakeChecked = true,
    this.safetyTrainingPassed = false,
    this.status = 'pending',
  });

  PendingMitra copyWith({
    String? status,
    InstructorTier? tier,
    String? instructorCode,
    bool? safetyTrainingPassed,
  }) {
    return PendingMitra(
      id: id,
      name: name,
      phone: phone,
      driverBackground: driverBackground,
      simType: simType,
      carInfo: carInfo,
      area: area,
      tier: tier ?? this.tier,
      instructorCode: instructorCode ?? this.instructorCode,
      ktpUploaded: ktpUploaded,
      simUploaded: simUploaded,
      stnkUploaded: stnkUploaded,
      dualBrakeChecked: dualBrakeChecked,
      safetyTrainingPassed: safetyTrainingPassed ?? this.safetyTrainingPassed,
      status: status ?? this.status,
    );
  }
}

class GraduationRecord {
  final String id;
  final String studentName;
  final String instructorName;
  final double avgScore;
  final String simStep;
  final String certNumber;
  final bool approved;

  const GraduationRecord({
    required this.id,
    required this.studentName,
    required this.instructorName,
    required this.avgScore,
    required this.simStep,
    required this.certNumber,
    required this.approved,
  });

  GraduationRecord copyWith({bool? approved}) {
    return GraduationRecord(
      id: id,
      studentName: studentName,
      instructorName: instructorName,
      avgScore: avgScore,
      simStep: simStep,
      certNumber: certNumber,
      approved: approved ?? this.approved,
    );
  }
}

class WalletTransaction {
  final String id;
  final String title;
  final String subtitle;
  final int amount;
  final bool isCredit;
  final String dateLabel;

  const WalletTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isCredit,
    required this.dateLabel,
  });
}

class ServiceAreaConfig {
  final String name;
  final int activeDrivers;
  final bool active;

  const ServiceAreaConfig({
    required this.name,
    required this.activeDrivers,
    required this.active,
  });

  ServiceAreaConfig copyWith({bool? active}) {
    return ServiceAreaConfig(
      name: name,
      activeDrivers: activeDrivers,
      active: active ?? this.active,
    );
  }
}

/// Pengajuan pelatihan driver perusahaan / logistik oleh klien korporat.
class CorporateTrainingRequest {
  final String id;
  final String companyName;
  final String contactPhone;
  final int driverCount;
  final String programName;
  final String dateLabel;
  final String status; // pending, scheduled, completed

  const CorporateTrainingRequest({
    required this.id,
    required this.companyName,
    required this.contactPhone,
    required this.driverCount,
    required this.programName,
    required this.dateLabel,
    this.status = 'pending',
  });

  CorporateTrainingRequest copyWith({String? status}) {
    return CorporateTrainingRequest(
      id: id,
      companyName: companyName,
      contactPhone: contactPhone,
      driverCount: driverCount,
      programName: programName,
      dateLabel: dateLabel,
      status: status ?? this.status,
    );
  }
}

/// Laporan komplain atau kendala sesi yang ditangani LPK.
class ComplaintReport {
  final String id;
  final String reporterName;
  final String targetName;
  final String category;
  final String message;
  final String dateLabel;
  final String status; // open, resolved

  const ComplaintReport({
    required this.id,
    required this.reporterName,
    required this.targetName,
    required this.category,
    required this.message,
    required this.dateLabel,
    this.status = 'open',
  });

  ComplaintReport copyWith({String? status}) {
    return ComplaintReport(
      id: id,
      reporterName: reporterName,
      targetName: targetName,
      category: category,
      message: message,
      dateLabel: dateLabel,
      status: status ?? this.status,
    );
  }
}

/// State terpusat yang menghubungkan CIJ Driving, CIJ Mitra, dan CIJ Master.
class AppState extends ChangeNotifier {
  static const int pilotTargetDrivers = 20;
  static const int pilotTargetStudents = 50;

  UserRole currentRole = UserRole.siswa;
  bool isLoggedIn = false;
  bool isSuperAdmin = false;
  bool isMaster = false;
  String currentUsername = '';
  String userName = '';
  String userEmail = '';
  String userPhone = '';
  String studentLocation = 'Purwokerto Utara';
  String studentAddress = '';
  String studentTransmission = 'Manual (MT)';

  // Pembagian uang default sesuai simulasi Rp 125.000:
  // Driver Rp 90.000 (72%), LPK Indotech Rp 20.000 (16%), Aplikasi Rp 15.000 (12%)
  int mitraSplitPercent = 72;
  int lpkSplitPercent = 16;
  int platformSplitPercent = 12;

  // Status Mitra Driver
  bool mitraIsOnline = false;
  double mitraServiceRadius = 5.0;
  List<String> mitraServiceAreas = ['Purwokerto Utara'];
  String mitraCarInfo = 'Belum ada armada terdaftar';
  String mitraInstructorCode = '';
  InstructorTier mitraTier = InstructorTier.bronze;
  int mitraWalletBalance = 0;
  int mitraMonthlySessions = 0;

  final List<Instructor> instructors = [];

  // Tarif per sesi dan paket kursus
  final List<DrivingPackage> packages = [
    const DrivingPackage(
      id: 'PKG-TRIAL',
      name: 'Trial',
      durationLabel: '60 menit',
      description: 'Pengenalan kendaraan dan posisi berkendara',
      sessions: 1,
      price: 75000,
      features: [
        'Durasi 60 menit',
        'Jemput ke lokasi',
        'Mobil rem ganda standar LPK',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-BASIC',
      name: 'Basic',
      durationLabel: '90 menit',
      description: 'Dasar setir, kopling, gas, dan pengereman',
      sessions: 1,
      price: 100000,
      features: [
        'Durasi 90 menit',
        'Jemput ke lokasi',
        'Evaluasi dasar instruktur',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-REG',
      name: 'Regular',
      durationLabel: '2 jam',
      description: 'Latihan jalan raya, tanjakan, dan parkir',
      sessions: 1,
      price: 125000,
      isPopular: true,
      features: [
        'Durasi 2 jam',
        'Jemput area Purwokerto',
        'Rapor nilai per sesi',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-5X',
      name: 'Paket 5x',
      durationLabel: '10 jam',
      description: '5 sesi latihan terstruktur (2 jam per sesi)',
      sessions: 5,
      price: 575000,
      features: [
        '5 kali pertemuan',
        'Jadwal fleksibel',
        'Rapor evaluasi 5 modul',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-10X',
      name: 'Paket 10x',
      durationLabel: '20 jam',
      description: '10 sesi lengkap + persiapan ujian SIM A',
      sessions: 10,
      price: 1050000,
      features: [
        '10 kali pertemuan',
        'Simulasi ujian SIM A',
        'Sertifikat kelulusan LPK',
      ],
    ),
  ];

  final List<BookingOrder> orders = [];

  final List<CurriculumModule> modules = [
    const CurriculumModule(
      id: 'MOD-1',
      title: 'Modul 1: Pengenalan dan Ergonomi',
      subtitle: 'Panel instrumen, spion, posisi duduk, dan pemeriksaan awal',
      completed: false,
    ),
    const CurriculumModule(
      id: 'MOD-2',
      title: 'Modul 2: Dasar Setir dan Pindah Gigi',
      subtitle: 'Koordinasi pedal, belok halus, dan pengereman bertahap',
      completed: false,
    ),
    const CurriculumModule(
      id: 'MOD-3',
      title: 'Modul 3: Stop dan Go Tanjakan',
      subtitle: 'Teknik rem tangan dan setengah kopling di tanjakan',
      completed: false,
    ),
    const CurriculumModule(
      id: 'MOD-4',
      title: 'Modul 4: Parkir dan Jalan Raya',
      subtitle: 'Parkir seri, paralel, dan lalu lintas padat',
      completed: false,
    ),
    const CurriculumModule(
      id: 'MOD-5',
      title: 'Modul 5: Simulasi Ujian SIM A',
      subtitle: 'Uji rambu, lintasan zig-zag, dan kesiapan Satpas',
      completed: false,
    ),
  ];

  final List<PendingMitra> pendingMitras = [];
  final List<GraduationRecord> graduations = [];
  final List<WalletTransaction> walletTransactions = [];
  final List<CorporateTrainingRequest> corporateRequests = [];
  final List<ComplaintReport> complaints = [];

  final List<ServiceAreaConfig> serviceAreas = [
    const ServiceAreaConfig(name: 'Purwokerto Utara', activeDrivers: 0, active: true),
    const ServiceAreaConfig(name: 'Purwokerto Timur', activeDrivers: 0, active: true),
    const ServiceAreaConfig(name: 'Purwokerto Selatan', activeDrivers: 0, active: true),
    const ServiceAreaConfig(name: 'Purwokerto Barat', activeDrivers: 0, active: true),
    const ServiceAreaConfig(name: 'Sokaraja', activeDrivers: 0, active: true),
    const ServiceAreaConfig(name: 'Baturraden', activeDrivers: 0, active: true),
  ];

  final List<LpkBranch> lpkBranches = [
    const LpkBranch(
      id: 'LPK-001',
      name: 'LPK Citra Indotech Jaya (HQ)',
      city: 'Purwokerto, Banyumas',
      licenseNumber: 'KEMNAKER/563/LPK-CIJ/2025',
      ownerName: 'Admin LPK CIJ',
      ownerPhone: '0811-2600-0001',
      activeDrivers: 0,
      activeStudents: 0,
      monthlyOmzet: 0,
      status: 'verified',
    ),
  ];

  // ── Actions ──────────────────────────────────────────────────────

  void setRole(UserRole role) {
    currentRole = role;
    notifyListeners();
  }

  void login({
    required String name,
    required String email,
    required UserRole role,
    String username = '',
    String phone = '',
    bool superAdmin = false,
    bool master = false,
  }) {
    isLoggedIn = true;
    isSuperAdmin = superAdmin || master;
    isMaster = master;
    currentUsername = username.isNotEmpty ? username : email.split('@').first;
    userName = name;
    userEmail = email;
    if (phone.isNotEmpty) userPhone = phone;
    currentRole = role;
    if (role == UserRole.mitra) {
      final matchingPending = pendingMitras.where(
        (m) => m.name.toLowerCase() == name.toLowerCase(),
      );
      if (matchingPending.isNotEmpty) {
        final pm = matchingPending.first;
        mitraCarInfo = pm.carInfo;
        mitraTier = pm.tier;
        if (pm.instructorCode.isNotEmpty) {
          mitraInstructorCode = pm.instructorCode;
        }
      }
      final matchingInst = instructors.where(
        (i) => i.name.toLowerCase() == name.toLowerCase(),
      );
      if (matchingInst.isNotEmpty) {
        final inst = matchingInst.first;
        mitraTier = inst.tier;
        if (inst.instructorCode.isNotEmpty) {
          mitraInstructorCode = inst.instructorCode;
        }
      }
    }
    notifyListeners();
  }

  void updateStudentProfile({
    required String fullName,
    required String phone,
    required String location,
    required String address,
    required String transmission,
  }) {
    if (fullName.trim().isNotEmpty) userName = fullName.trim();
    userPhone = phone.trim();
    studentLocation = location;
    studentAddress = address.trim();
    studentTransmission = transmission;
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    isSuperAdmin = false;
    isMaster = false;
    currentUsername = '';
    userName = '';
    userEmail = '';
    userPhone = '';
    studentAddress = '';
    currentRole = UserRole.siswa;
    notifyListeners();
  }

  void setStudentLocation(String area) {
    studentLocation = area;
    notifyListeners();
  }

  /// Dana pembayaran siswa yang masih ditahan (escrow) hingga kursus/order selesai.
  int get mitraEscrowBalance => orders
      .where((o) => o.stage != TripStage.completed && o.stage != TripStage.rejected)
      .fold<int>(0, (sum, o) => sum + o.mitraEarning);

  bool get hasOngoingCourse => orders.any(
        (o) => o.stage != TripStage.completed && o.stage != TripStage.rejected,
      );

  /// Saldo baru bisa dicairkan ke rekening bank setelah kursus mengemudi selesai
  /// dan saldo mitra siap cair minimal Rp 50.000 (mencakup 1 sesi Trial/Basic/Regular).
  bool get canWithdrawMitraWallet => mitraWalletBalance >= 50000;

  void toggleMitraOnline(bool val) {
    mitraIsOnline = val;
    for (int i = 0; i < instructors.length; i++) {
      final inst = instructors[i];
      if (userName.isNotEmpty && inst.name.toLowerCase() == userName.toLowerCase()) {
        instructors[i] = inst.copyWith(isOnline: val);
      }
    }
    notifyListeners();
  }

  void setMitraRadius(double val) {
    mitraServiceRadius = val;
    notifyListeners();
  }

  void toggleMitraArea(String area) {
    if (mitraServiceAreas.contains(area)) {
      if (mitraServiceAreas.length > 1) mitraServiceAreas.remove(area);
    } else {
      mitraServiceAreas.add(area);
    }
    notifyListeners();
  }

  void createBooking({
    required Instructor instructor,
    required DrivingPackage package,
    required DateTime date,
    required String timeSlot,
    required String transmission,
    required String pickupAddress,
    ServiceCategory serviceCategory = ServiceCategory.drivingCourse,
    String destinationAddress = '',
    int? customTotalPrice,
  }) {
    final finalPrice = customTotalPrice ?? package.price;
    final mitraTotalShare = (finalPrice * mitraSplitPercent / 100).round();
    final newOrder = BookingOrder(
      id: 'ORD-${9822 + orders.length}',
      serviceCategory: serviceCategory,
      studentName: userName,
      studentPhone: userPhone.isNotEmpty ? userPhone : '0812-3456-7890',
      pickupAddress: pickupAddress,
      destinationAddress: destinationAddress,
      distanceKm: instructor.distanceKm,
      instructorId: instructor.id,
      instructorName: instructor.name,
      carInfo: '${instructor.carModel} - ${instructor.plateNumber}',
      transmission: transmission,
      packageName: serviceCategory == ServiceCategory.rideTransfer
          ? 'Antar-Jemput'
          : package.name,
      date: date,
      timeSlot: timeSlot,
      totalPrice: finalPrice,
      mitraEarning: mitraTotalShare,
      sessionIndex: 1,
      totalSessions: serviceCategory == ServiceCategory.rideTransfer ? 1 : package.sessions,
      stage: TripStage.pending,
    );
    orders.insert(0, newOrder);
    notifyListeners();
  }

  void updateOrderStage(String orderId, TripStage newStage) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    final order = orders[idx];
    if (order.stage == TripStage.completed) return;

    orders[idx] = order.copyWith(stage: newStage);

    // Dana order hanya cair ke saldo mitra setelah sesi selesai.
    if (newStage == TripStage.completed) {
      mitraWalletBalance += order.mitraEarning;
      mitraMonthlySessions += order.totalSessions;
      walletTransactions.insert(
        0,
        WalletTransaction(
          id: 'TRX-${walletTransactions.length + 10}',
          title: '${order.serviceCategory == ServiceCategory.rideTransfer ? 'Antar-Jemput' : 'Kursus'} Selesai - ${order.studentName}',
          subtitle: 'Bagi hasil $mitraSplitPercent% (${order.packageName})',
          amount: order.mitraEarning,
          isCredit: true,
          dateLabel: 'Baru saja',
        ),
      );
    }
    notifyListeners();
  }

  void submitEvaluation({
    required String moduleId,
    required int score,
    required String notes,
  }) {
    final idx = modules.indexWhere((m) => m.id == moduleId);
    if (idx != -1) {
      modules[idx] = modules[idx].copyWith(
        completed: true,
        score: score,
        instructorNotes: notes,
      );
      notifyListeners();
    }
  }

  bool withdrawWallet(int amount, String bankTarget) {
    if (amount <= 0 || amount > mitraWalletBalance || !canWithdrawMitraWallet) {
      return false;
    }
    mitraWalletBalance -= amount;
    walletTransactions.insert(
      0,
      WalletTransaction(
        id: 'WD-${walletTransactions.length + 10}',
        title: 'Pencairan ke $bankTarget',
        subtitle: 'Transfer rekening bank mitra',
        amount: amount,
        isCredit: false,
        dateLabel: 'Baru saja',
      ),
    );
    notifyListeners();
    return true;
  }

  void registerNewMitraApplication({
    required String name,
    required String phone,
    required String carInfo,
    required String simType,
    required String area,
  }) {
    pendingMitras.insert(
      0,
      PendingMitra(
        id: 'MIT-0${pendingMitras.length + 10}',
        name: name,
        phone: phone,
        driverBackground: 'Calon Instruktur',
        simType: simType,
        carInfo: carInfo,
        area: area,
        tier: InstructorTier.bronze,
        status: 'pending',
      ),
    );
    notifyListeners();
  }

  void approveMitra(String id, {InstructorTier tier = InstructorTier.silver}) {
    final idx = pendingMitras.indexWhere((m) => m.id == id);
    if (idx == -1) return;
    final m = pendingMitras[idx];
    final assignedCode = m.instructorCode.isNotEmpty
        ? m.instructorCode
        : 'INS-${(101 + instructors.length)}';
    pendingMitras[idx] = m.copyWith(
      status: 'approved',
      tier: tier,
      instructorCode: assignedCode,
      safetyTrainingPassed: tier != InstructorTier.bronze,
    );

    if (userName.isNotEmpty && m.name.toLowerCase() == userName.toLowerCase()) {
      mitraInstructorCode = assignedCode;
      mitraTier = tier;
    }

    if (!instructors.any((i) => i.name == m.name)) {
      final parts = m.carInfo.contains('•')
          ? m.carInfo.split('•')
          : m.carInfo.contains('-')
              ? m.carInfo.split('-')
              : [m.carInfo];
      final carModel = parts.first.trim();
      final plateNumber = parts.length > 1 ? parts.last.trim() : 'R 2026 LP';

      instructors.add(
        Instructor(
          id: m.id,
          instructorCode: assignedCode,
          tier: tier,
          name: m.name,
          initial: m.name.trim().split(' ').take(2).map((w) => w[0].toUpperCase()).join(),
          originDriver: tier.roleTitle,
          carModel: carModel,
          plateNumber: plateNumber,
          rating: 5.0,
          reviews: 1,
          distanceKm: 3.1,
          etaMinutes: 10,
          transmissions: const ['Manual', 'Matic'],
          experienceYears: tier == InstructorTier.gold ? 5 : 2,
          sessionsCompleted: 0,
          area: m.area,
          isOnline: true,
          dualBrakeVerified: true,
          mapX: 0.48,
          mapY: 0.72,
        ),
      );
    }
    notifyListeners();
  }

  void setInstructorTier(String instructorId, InstructorTier newTier) {
    final idx = instructors.indexWhere((i) => i.id == instructorId);
    if (idx != -1) {
      final inst = instructors[idx];
      instructors[idx] = inst.copyWith(tier: newTier);
      if (userName.isNotEmpty && inst.name.toLowerCase() == userName.toLowerCase()) {
        mitraTier = newTier;
      }
    }
    final pIdx = pendingMitras.indexWhere((m) => m.id == instructorId);
    if (pIdx != -1) {
      pendingMitras[pIdx] = pendingMitras[pIdx].copyWith(tier: newTier);
    }
    notifyListeners();
  }

  void submitCorporateTraining({
    required String companyName,
    required String contactPhone,
    required int driverCount,
    required String programName,
    required String dateLabel,
  }) {
    corporateRequests.insert(
      0,
      CorporateTrainingRequest(
        id: 'CORP-${101 + corporateRequests.length}',
        companyName: companyName.trim(),
        contactPhone: contactPhone.trim(),
        driverCount: driverCount,
        programName: programName.trim(),
        dateLabel: dateLabel.trim(),
        status: 'pending',
      ),
    );
    notifyListeners();
  }

  void updateCorporateRequestStatus(String id, String status) {
    final idx = corporateRequests.indexWhere((c) => c.id == id);
    if (idx != -1) {
      corporateRequests[idx] = corporateRequests[idx].copyWith(status: status);
      notifyListeners();
    }
  }

  void submitComplaint({
    required String targetName,
    required String category,
    required String message,
  }) {
    complaints.insert(
      0,
      ComplaintReport(
        id: 'CMP-${101 + complaints.length}',
        reporterName: userName.isNotEmpty ? userName : 'Siswa',
        targetName: targetName.trim(),
        category: category,
        message: message.trim(),
        dateLabel: 'Baru saja',
        status: 'open',
      ),
    );
    notifyListeners();
  }

  void resolveComplaint(String id) {
    final idx = complaints.indexWhere((c) => c.id == id);
    if (idx != -1) {
      complaints[idx] = complaints[idx].copyWith(status: 'resolved');
      notifyListeners();
    }
  }

  void approveGraduation(String id) {
    final idx = graduations.indexWhere((g) => g.id == id);
    if (idx != -1) {
      graduations[idx] = graduations[idx].copyWith(approved: true);
      notifyListeners();
    }
  }

  void updateSplit(int mitra, int lpk) {
    final platform = 100 - mitra - lpk;
    if (platform < 5) return;
    mitraSplitPercent = mitra;
    lpkSplitPercent = lpk;
    platformSplitPercent = platform;
    notifyListeners();
  }

  void toggleServiceArea(int index) {
    serviceAreas[index] = serviceAreas[index].copyWith(active: !serviceAreas[index].active);
    notifyListeners();
  }

  void setLpkBranchStatus(String id, String status) {
    final idx = lpkBranches.indexWhere((b) => b.id == id);
    if (idx != -1) {
      lpkBranches[idx] = lpkBranches[idx].copyWith(status: status);
      notifyListeners();
    }
  }

  void registerLpkBranch({
    required String name,
    required String city,
    required String licenseNumber,
    required String ownerName,
    required String ownerPhone,
  }) {
    lpkBranches.insert(
      0,
      LpkBranch(
        id: 'LPK-00${lpkBranches.length + 1}',
        name: name,
        city: city,
        licenseNumber: licenseNumber,
        ownerName: ownerName,
        ownerPhone: ownerPhone,
        activeDrivers: 0,
        activeStudents: 0,
        monthlyOmzet: 0,
        status: 'pending',
      ),
    );
    notifyListeners();
  }

  int get totalBranchOmzet =>
      orders.where((o) => o.stage != TripStage.rejected).fold<int>(0, (sum, o) => sum + o.totalPrice);

  int get activeStudentCount => orders.map((o) => o.studentName).toSet().length;

  int get totalNationalOmzet =>
      totalBranchOmzet +
      lpkBranches.where((b) => b.status == 'verified').fold<int>(0, (sum, b) => sum + b.monthlyOmzet);

  int get totalNationalDrivers =>
      instructors.length +
      lpkBranches.where((b) => b.status == 'verified').fold<int>(0, (sum, b) => sum + b.activeDrivers);

  int get totalNationalStudents =>
      activeStudentCount +
      lpkBranches.where((b) => b.status == 'verified').fold<int>(0, (sum, b) => sum + b.activeStudents);

  double get studentAvgScore {
    final scored = modules.where((m) => m.score != null).toList();
    if (scored.isEmpty) return 0;
    return scored.fold<int>(0, (s, m) => s + m.score!) / scored.length;
  }

  bool get studentCertApproved {
    final rec = graduations.where((g) => g.studentName == userName).toList();
    return rec.isNotEmpty && rec.first.approved;
  }
}

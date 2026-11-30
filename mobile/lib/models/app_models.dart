import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/ecosystem_sync_service.dart';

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

  Map<String, dynamic> toJson(int updatedAt) => {
        'id': id,
        'instructorCode': instructorCode,
        'tier': tier.name,
        'name': name,
        'initial': initial,
        'originDriver': originDriver,
        'carModel': carModel,
        'plateNumber': plateNumber,
        'rating': rating,
        'reviews': reviews,
        'distanceKm': distanceKm,
        'etaMinutes': etaMinutes,
        'transmissions': transmissions,
        'experienceYears': experienceYears,
        'sessionsCompleted': sessionsCompleted,
        'area': area,
        'isOnline': isOnline,
        'dualBrakeVerified': dualBrakeVerified,
        'mapX': mapX,
        'mapY': mapY,
        'updatedAt': updatedAt,
      };

  static Instructor fromJson(Map<String, dynamic> json) {
    final tierName = (json['tier'] as String? ?? 'silver');
    final tier = InstructorTier.values.firstWhere(
      (t) => t.name == tierName,
      orElse: () => InstructorTier.silver,
    );
    return Instructor(
      id: json['id']?.toString() ?? '',
      instructorCode: json['instructorCode']?.toString() ?? '',
      tier: tier,
      name: json['name']?.toString() ?? 'Instruktur',
      initial: json['initial']?.toString() ?? 'I',
      originDriver: json['originDriver']?.toString() ?? 'Instruktur',
      carModel: json['carModel']?.toString() ?? 'Kendaraan LPK',
      plateNumber: json['plateNumber']?.toString() ?? '-',
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      reviews: (json['reviews'] as num?)?.toInt() ?? 1,
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 2.5,
      etaMinutes: (json['etaMinutes'] as num?)?.toInt() ?? 8,
      transmissions: (json['transmissions'] as List?)?.map((e) => e.toString()).toList() ??
          const ['Manual', 'Matic'],
      experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 2,
      sessionsCompleted: (json['sessionsCompleted'] as num?)?.toInt() ?? 0,
      area: json['area']?.toString() ?? 'Purwokerto Utara',
      isOnline: json['isOnline'] as bool? ?? false,
      dualBrakeVerified: json['dualBrakeVerified'] as bool? ?? true,
      mapX: (json['mapX'] as num?)?.toDouble() ?? 0.5,
      mapY: (json['mapY'] as num?)?.toDouble() ?? 0.5,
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

  Map<String, dynamic> toJson(int updatedAt) => {
        'id': id,
        'serviceCategory': serviceCategory.name,
        'studentName': studentName,
        'studentPhone': studentPhone,
        'pickupAddress': pickupAddress,
        'destinationAddress': destinationAddress,
        'distanceKm': distanceKm,
        'instructorId': instructorId,
        'instructorName': instructorName,
        'carInfo': carInfo,
        'transmission': transmission,
        'packageName': packageName,
        'dateIso': date.toIso8601String(),
        'timeSlot': timeSlot,
        'totalPrice': totalPrice,
        'mitraEarning': mitraEarning,
        'sessionIndex': sessionIndex,
        'totalSessions': totalSessions,
        'stage': stage.name,
        'updatedAt': updatedAt,
      };

  static BookingOrder fromJson(Map<String, dynamic> json) {
    final catName = json['serviceCategory']?.toString() ?? 'drivingCourse';
    final stageName = json['stage']?.toString() ?? 'pending';
    return BookingOrder(
      id: json['id']?.toString() ?? '',
      serviceCategory: ServiceCategory.values.firstWhere(
        (c) => c.name == catName,
        orElse: () => ServiceCategory.drivingCourse,
      ),
      studentName: json['studentName']?.toString() ?? 'Siswa',
      studentPhone: json['studentPhone']?.toString() ?? '-',
      pickupAddress: json['pickupAddress']?.toString() ?? '-',
      destinationAddress: json['destinationAddress']?.toString() ?? '',
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 2.5,
      instructorId: json['instructorId']?.toString() ?? '',
      instructorName: json['instructorName']?.toString() ?? 'Instruktur',
      carInfo: json['carInfo']?.toString() ?? '-',
      transmission: json['transmission']?.toString() ?? 'Manual',
      packageName: json['packageName']?.toString() ?? 'Regular',
      date: DateTime.tryParse(json['dateIso']?.toString() ?? '') ?? DateTime.now(),
      timeSlot: json['timeSlot']?.toString() ?? '09:00 - 11:00 WIB',
      totalPrice: (json['totalPrice'] as num?)?.toInt() ?? 0,
      mitraEarning: (json['mitraEarning'] as num?)?.toInt() ?? 0,
      sessionIndex: (json['sessionIndex'] as num?)?.toInt() ?? 1,
      totalSessions: (json['totalSessions'] as num?)?.toInt() ?? 1,
      stage: TripStage.values.firstWhere(
        (s) => s.name == stageName,
        orElse: () => TripStage.pending,
      ),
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

  Map<String, dynamic> toJson(int updatedAt) => {
        'id': id,
        'name': name,
        'phone': phone,
        'driverBackground': driverBackground,
        'simType': simType,
        'carInfo': carInfo,
        'area': area,
        'tier': tier.name,
        'instructorCode': instructorCode,
        'ktpUploaded': ktpUploaded,
        'simUploaded': simUploaded,
        'stnkUploaded': stnkUploaded,
        'dualBrakeChecked': dualBrakeChecked,
        'safetyTrainingPassed': safetyTrainingPassed,
        'status': status,
        'updatedAt': updatedAt,
      };

  static PendingMitra fromJson(Map<String, dynamic> json) {
    final tierName = json['tier']?.toString() ?? 'bronze';
    return PendingMitra(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Mitra',
      phone: json['phone']?.toString() ?? '-',
      driverBackground: json['driverBackground']?.toString() ?? 'Calon Instruktur',
      simType: json['simType']?.toString() ?? 'SIM A Aktif',
      carInfo: json['carInfo']?.toString() ?? '-',
      area: json['area']?.toString() ?? 'Purwokerto Utara',
      tier: InstructorTier.values.firstWhere(
        (t) => t.name == tierName,
        orElse: () => InstructorTier.bronze,
      ),
      instructorCode: json['instructorCode']?.toString() ?? '',
      ktpUploaded: json['ktpUploaded'] as bool? ?? true,
      simUploaded: json['simUploaded'] as bool? ?? true,
      stnkUploaded: json['stnkUploaded'] as bool? ?? true,
      dualBrakeChecked: json['dualBrakeChecked'] as bool? ?? true,
      safetyTrainingPassed: json['safetyTrainingPassed'] as bool? ?? false,
      status: json['status']?.toString() ?? 'pending',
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

  EcosystemSyncService? _syncService;
  int _lastTs = 0;
  final Map<String, int> _instructorUpdatedAt = {};
  final Map<String, int> _pendingMitraUpdatedAt = {};
  final Map<String, int> _orderUpdatedAt = {};
  final Map<String, int> _moduleUpdatedAt = {};
  final Map<String, int> _corporateUpdatedAt = {};
  final Map<String, int> _complaintUpdatedAt = {};
  int _splitUpdatedAt = 0;
  final Set<String> _creditedOrderIds = {};

  AppState({bool enableSync = true}) {
    if (enableSync) {
      _syncService = EcosystemSyncService(
        buildSnapshot: toSharedSnapshot,
        hasShareableData: _hasShareableData,
        applyRemoteSnapshot: mergeSharedSnapshot,
      )..start();
    }
  }

  @override
  void dispose() {
    _syncService?.dispose();
    super.dispose();
  }

  int _nextTs() {
    final now = DateTime.now().millisecondsSinceEpoch;
    _lastTs = now > _lastTs ? now : _lastTs + 1;
    return _lastTs;
  }

  void _notifyChanged({bool sync = false}) {
    notifyListeners();
    if (sync && _syncService != null) {
      unawaited(_syncService!.pushNow());
    }
  }

  Future<void> refreshSync() async {
    await _syncService?.requestRefresh();
  }

  bool _hasShareableData() =>
      instructors.isNotEmpty ||
      pendingMitras.isNotEmpty ||
      orders.isNotEmpty ||
      corporateRequests.isNotEmpty ||
      complaints.isNotEmpty ||
      modules.any((m) => m.completed || m.score != null) ||
      _splitUpdatedAt > 0;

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

  bool _isBuiltInDemoOrDefaultMitra(String email) {
    final clean = email.trim().toLowerCase();
    return clean == 'demo.mitra@cij.id' || clean == 'mitra@lpk-cij.id';
  }

  void _ensureVerifiedMitraInstructor({
    required String email,
    required String name,
    required bool online,
  }) {
    final existingIdx = instructors.indexWhere(
      (i) => i.name.toLowerCase() == name.toLowerCase(),
    );
    if (existingIdx != -1) {
      final inst = instructors[existingIdx];
      mitraCarInfo = '${inst.carModel} - ${inst.plateNumber}';
      mitraTier = inst.tier;
      if (inst.instructorCode.isNotEmpty) {
        mitraInstructorCode = inst.instructorCode;
      }
      if (inst.isOnline != online) {
        instructors[existingIdx] = inst.copyWith(isOnline: online);
        _instructorUpdatedAt[inst.id] = _nextTs();
      }
      return;
    }

    if (!_isBuiltInDemoOrDefaultMitra(email)) return;

    final isDemo = email.trim().toLowerCase() == 'demo.mitra@cij.id';
    final inst = Instructor(
      id: isDemo ? 'MIT-DEMO' : 'MIT-001',
      instructorCode: isDemo ? 'INS-DEMO' : 'INS-001',
      tier: isDemo ? InstructorTier.silver : InstructorTier.gold,
      name: name,
      initial: name.trim().isNotEmpty
          ? name.trim().split(' ').take(2).map((w) => w[0].toUpperCase()).join()
          : 'M',
      originDriver: isDemo ? 'Instruktur Demo LPK' : 'Instruktur Senior LPK',
      carModel: isDemo ? 'Toyota Avanza' : 'Daihatsu Xenia',
      plateNumber: isDemo ? 'R 1842 BS' : 'R 1029 AB',
      rating: 5.0,
      reviews: 1,
      distanceKm: 2.4,
      etaMinutes: 8,
      transmissions: const ['Manual', 'Matic'],
      experienceYears: isDemo ? 3 : 6,
      sessionsCompleted: 0,
      area: isDemo ? 'Purwokerto Utara' : 'Purwokerto Timur',
      isOnline: online,
      dualBrakeVerified: true,
      mapX: 0.46,
      mapY: 0.64,
    );
    instructors.add(inst);
    _instructorUpdatedAt[inst.id] = _nextTs();
    mitraCarInfo = '${inst.carModel} - ${inst.plateNumber}';
    mitraTier = inst.tier;
    mitraInstructorCode = inst.instructorCode;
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
      _ensureVerifiedMitraInstructor(
        email: email,
        name: name,
        online: mitraIsOnline,
      );
    }
    _notifyChanged(sync: role == UserRole.mitra);
    unawaited(refreshSync());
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
    _notifyChanged();
  }

  void logout() {
    if (currentRole == UserRole.mitra && mitraIsOnline) {
      mitraIsOnline = false;
      for (int i = 0; i < instructors.length; i++) {
        final inst = instructors[i];
        if (userName.isNotEmpty && inst.name.toLowerCase() == userName.toLowerCase()) {
          instructors[i] = inst.copyWith(isOnline: false);
          _instructorUpdatedAt[inst.id] = _nextTs();
        }
      }
      unawaited(_syncService?.pushNow());
    }
    isLoggedIn = false;
    isSuperAdmin = false;
    isMaster = false;
    currentUsername = '';
    userName = '';
    userEmail = '';
    userPhone = '';
    studentAddress = '';
    mitraIsOnline = false;
    currentRole = UserRole.siswa;
    _notifyChanged();
  }

  void setStudentLocation(String area) {
    studentLocation = area;
    _notifyChanged();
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
    bool updatedAny = false;
    for (int i = 0; i < instructors.length; i++) {
      final inst = instructors[i];
      if (userName.isNotEmpty && inst.name.toLowerCase() == userName.toLowerCase()) {
        instructors[i] = inst.copyWith(isOnline: val);
        _instructorUpdatedAt[inst.id] = _nextTs();
        updatedAny = true;
      }
    }
    if (!updatedAny && userName.isNotEmpty && _isBuiltInDemoOrDefaultMitra(userEmail)) {
      _ensureVerifiedMitraInstructor(
        email: userEmail,
        name: userName,
        online: val,
      );
    }
    _notifyChanged(sync: true);
  }

  void setMitraRadius(double val) {
    mitraServiceRadius = val;
    _notifyChanged();
  }

  void toggleMitraArea(String area) {
    if (mitraServiceAreas.contains(area)) {
      if (mitraServiceAreas.length > 1) mitraServiceAreas.remove(area);
    } else {
      mitraServiceAreas.add(area);
    }
    _notifyChanged();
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
    _orderUpdatedAt[newOrder.id] = _nextTs();
    _notifyChanged(sync: true);
  }

  void updateOrderStage(String orderId, TripStage newStage) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    final order = orders[idx];
    if (order.stage == TripStage.completed) return;

    orders[idx] = order.copyWith(stage: newStage);
    _orderUpdatedAt[order.id] = _nextTs();

    // Dana order hanya cair ke saldo mitra setelah sesi selesai.
    if (newStage == TripStage.completed && !_creditedOrderIds.contains(order.id)) {
      _creditedOrderIds.add(order.id);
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
    _notifyChanged(sync: true);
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
      _moduleUpdatedAt[moduleId] = _nextTs();
      _notifyChanged(sync: true);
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
    _notifyChanged();
    return true;
  }

  void registerNewMitraApplication({
    required String name,
    required String phone,
    required String carInfo,
    required String simType,
    required String area,
  }) {
    final pm = PendingMitra(
      id: 'MIT-0${pendingMitras.length + 10}',
      name: name,
      phone: phone,
      driverBackground: 'Calon Instruktur',
      simType: simType,
      carInfo: carInfo,
      area: area,
      tier: InstructorTier.bronze,
      status: 'pending',
    );
    pendingMitras.insert(0, pm);
    _pendingMitraUpdatedAt[pm.id] = _nextTs();
    _notifyChanged(sync: true);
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
    _pendingMitraUpdatedAt[m.id] = _nextTs();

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

      final inst = Instructor(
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
      );
      instructors.add(inst);
      _instructorUpdatedAt[inst.id] = _nextTs();
    }
    _notifyChanged(sync: true);
  }

  void setInstructorTier(String instructorId, InstructorTier newTier) {
    final idx = instructors.indexWhere((i) => i.id == instructorId);
    if (idx != -1) {
      final inst = instructors[idx];
      instructors[idx] = inst.copyWith(tier: newTier);
      _instructorUpdatedAt[inst.id] = _nextTs();
      if (userName.isNotEmpty && inst.name.toLowerCase() == userName.toLowerCase()) {
        mitraTier = newTier;
      }
    }
    final pIdx = pendingMitras.indexWhere((m) => m.id == instructorId);
    if (pIdx != -1) {
      pendingMitras[pIdx] = pendingMitras[pIdx].copyWith(tier: newTier);
      _pendingMitraUpdatedAt[pendingMitras[pIdx].id] = _nextTs();
    }
    _notifyChanged(sync: true);
  }

  void submitCorporateTraining({
    required String companyName,
    required String contactPhone,
    required int driverCount,
    required String programName,
    required String dateLabel,
  }) {
    final req = CorporateTrainingRequest(
      id: 'CORP-${101 + corporateRequests.length}',
      companyName: companyName.trim(),
      contactPhone: contactPhone.trim(),
      driverCount: driverCount,
      programName: programName.trim(),
      dateLabel: dateLabel.trim(),
      status: 'pending',
    );
    corporateRequests.insert(0, req);
    _corporateUpdatedAt[req.id] = _nextTs();
    _notifyChanged(sync: true);
  }

  void updateCorporateRequestStatus(String id, String status) {
    final idx = corporateRequests.indexWhere((c) => c.id == id);
    if (idx != -1) {
      corporateRequests[idx] = corporateRequests[idx].copyWith(status: status);
      _corporateUpdatedAt[id] = _nextTs();
      _notifyChanged(sync: true);
    }
  }

  void submitComplaint({
    required String targetName,
    required String category,
    required String message,
  }) {
    final report = ComplaintReport(
      id: 'CMP-${101 + complaints.length}',
      reporterName: userName.isNotEmpty ? userName : 'Siswa',
      targetName: targetName.trim(),
      category: category,
      message: message.trim(),
      dateLabel: 'Baru saja',
      status: 'open',
    );
    complaints.insert(0, report);
    _complaintUpdatedAt[report.id] = _nextTs();
    _notifyChanged(sync: true);
  }

  void resolveComplaint(String id) {
    final idx = complaints.indexWhere((c) => c.id == id);
    if (idx != -1) {
      complaints[idx] = complaints[idx].copyWith(status: 'resolved');
      _complaintUpdatedAt[id] = _nextTs();
      _notifyChanged(sync: true);
    }
  }

  void approveGraduation(String id) {
    final idx = graduations.indexWhere((g) => g.id == id);
    if (idx != -1) {
      graduations[idx] = graduations[idx].copyWith(approved: true);
      _notifyChanged(sync: true);
    }
  }

  void updateSplit(int mitra, int lpk) {
    final platform = 100 - mitra - lpk;
    if (platform < 5) return;
    mitraSplitPercent = mitra;
    lpkSplitPercent = lpk;
    platformSplitPercent = platform;
    _splitUpdatedAt = _nextTs();
    _notifyChanged(sync: true);
  }

  void toggleServiceArea(int index) {
    serviceAreas[index] = serviceAreas[index].copyWith(active: !serviceAreas[index].active);
    _notifyChanged();
  }

  void setLpkBranchStatus(String id, String status) {
    final idx = lpkBranches.indexWhere((b) => b.id == id);
    if (idx != -1) {
      lpkBranches[idx] = lpkBranches[idx].copyWith(status: status);
      _notifyChanged(sync: true);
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
    _notifyChanged(sync: true);
  }

  /// Serializes shared ecosystem entities for cross-app real-time sync.
  Map<String, dynamic> toSharedSnapshot() {
    return {
      'instructors': instructors
          .map((i) => i.toJson(_instructorUpdatedAt[i.id] ?? 1))
          .toList(),
      'pendingMitras': pendingMitras
          .map((m) => m.toJson(_pendingMitraUpdatedAt[m.id] ?? 1))
          .toList(),
      'orders': orders
          .map((o) => o.toJson(_orderUpdatedAt[o.id] ?? 1))
          .toList(),
      'modules': modules
          .where((m) => m.completed || m.score != null)
          .map((m) => {
                'id': m.id,
                'completed': m.completed,
                'score': m.score,
                'instructorNotes': m.instructorNotes,
                'updatedAt': _moduleUpdatedAt[m.id] ?? 1,
              })
          .toList(),
      'corporateRequests': corporateRequests
          .map((c) => {
                'id': c.id,
                'companyName': c.companyName,
                'contactPhone': c.contactPhone,
                'driverCount': c.driverCount,
                'programName': c.programName,
                'dateLabel': c.dateLabel,
                'status': c.status,
                'updatedAt': _corporateUpdatedAt[c.id] ?? 1,
              })
          .toList(),
      'complaints': complaints
          .map((c) => {
                'id': c.id,
                'reporterName': c.reporterName,
                'targetName': c.targetName,
                'category': c.category,
                'message': c.message,
                'dateLabel': c.dateLabel,
                'status': c.status,
                'updatedAt': _complaintUpdatedAt[c.id] ?? 1,
              })
          .toList(),
      'splitConfig': {
        'mitra': mitraSplitPercent,
        'lpk': lpkSplitPercent,
        'platform': platformSplitPercent,
        'updatedAt': _splitUpdatedAt,
      },
    };
  }

  /// Merges remote snapshot by entity timestamp without clobbering local session state.
  void mergeSharedSnapshot(Map<String, dynamic> data) {
    bool changed = false;

    final rawInstructors = data['instructors'];
    if (rawInstructors is List) {
      for (final item in rawInstructors) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final id = map['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        final ts = (map['updatedAt'] as num?)?.toInt() ?? 1;
        final localTs = _instructorUpdatedAt[id] ?? 0;
        if (ts > localTs) {
          final remote = Instructor.fromJson(map);
          final idx = instructors.indexWhere((i) => i.id == id);
          if (idx == -1) {
            instructors.add(remote);
          } else {
            instructors[idx] = remote;
          }
          _instructorUpdatedAt[id] = ts;
          if (currentRole == UserRole.mitra &&
              userName.isNotEmpty &&
              remote.name.toLowerCase() == userName.toLowerCase()) {
            mitraTier = remote.tier;
            if (remote.instructorCode.isNotEmpty) {
              mitraInstructorCode = remote.instructorCode;
            }
          }
          changed = true;
        }
      }
    }

    final rawPending = data['pendingMitras'];
    if (rawPending is List) {
      for (final item in rawPending) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final id = map['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        final ts = (map['updatedAt'] as num?)?.toInt() ?? 1;
        final localTs = _pendingMitraUpdatedAt[id] ?? 0;
        final remote = PendingMitra.fromJson(map);
        final idx = pendingMitras.indexWhere((m) => m.id == id);
        final shouldTake = idx == -1 ||
            ts > localTs ||
            (remote.status == 'approved' && pendingMitras[idx].status != 'approved');
        if (shouldTake) {
          if (idx == -1) {
            pendingMitras.insert(0, remote);
          } else {
            pendingMitras[idx] = remote;
          }
          _pendingMitraUpdatedAt[id] = max(ts, localTs);
          changed = true;
        }
      }
    }

    final rawOrders = data['orders'];
    if (rawOrders is List) {
      for (final item in rawOrders) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final id = map['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        final ts = (map['updatedAt'] as num?)?.toInt() ?? 1;
        final localTs = _orderUpdatedAt[id] ?? 0;
        final remote = BookingOrder.fromJson(map);
        final idx = orders.indexWhere((o) => o.id == id);
        final shouldTake = idx == -1 ||
            ts > localTs ||
            (remote.stage.index > orders[idx].stage.index && orders[idx].stage != TripStage.rejected);
        if (shouldTake) {
          if (idx == -1) {
            orders.insert(0, remote);
          } else {
            orders[idx] = remote;
          }
          _orderUpdatedAt[id] = max(ts, localTs);
          changed = true;
        }
      }
    }

    final rawModules = data['modules'];
    if (rawModules is List) {
      for (final item in rawModules) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final id = map['id']?.toString() ?? '';
        final ts = (map['updatedAt'] as num?)?.toInt() ?? 1;
        if (ts > (_moduleUpdatedAt[id] ?? 0)) {
          final idx = modules.indexWhere((m) => m.id == id);
          if (idx != -1) {
            modules[idx] = modules[idx].copyWith(
              completed: map['completed'] as bool? ?? false,
              score: (map['score'] as num?)?.toInt(),
              instructorNotes: map['instructorNotes']?.toString(),
            );
            _moduleUpdatedAt[id] = ts;
            changed = true;
          }
        }
      }
    }

    final rawCorp = data['corporateRequests'];
    if (rawCorp is List) {
      for (final item in rawCorp) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final id = map['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        final ts = (map['updatedAt'] as num?)?.toInt() ?? 1;
        if (ts > (_corporateUpdatedAt[id] ?? 0)) {
          final req = CorporateTrainingRequest(
            id: id,
            companyName: map['companyName']?.toString() ?? '-',
            contactPhone: map['contactPhone']?.toString() ?? '-',
            driverCount: (map['driverCount'] as num?)?.toInt() ?? 10,
            programName: map['programName']?.toString() ?? 'Safety Driving',
            dateLabel: map['dateLabel']?.toString() ?? '-',
            status: map['status']?.toString() ?? 'pending',
          );
          final idx = corporateRequests.indexWhere((c) => c.id == id);
          if (idx == -1) {
            corporateRequests.insert(0, req);
          } else {
            corporateRequests[idx] = req;
          }
          _corporateUpdatedAt[id] = ts;
          changed = true;
        }
      }
    }

    final rawComplaints = data['complaints'];
    if (rawComplaints is List) {
      for (final item in rawComplaints) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final id = map['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        final ts = (map['updatedAt'] as num?)?.toInt() ?? 1;
        if (ts > (_complaintUpdatedAt[id] ?? 0)) {
          final rep = ComplaintReport(
            id: id,
            reporterName: map['reporterName']?.toString() ?? 'Siswa',
            targetName: map['targetName']?.toString() ?? '-',
            category: map['category']?.toString() ?? 'Kendala',
            message: map['message']?.toString() ?? '',
            dateLabel: map['dateLabel']?.toString() ?? 'Baru saja',
            status: map['status']?.toString() ?? 'open',
          );
          final idx = complaints.indexWhere((c) => c.id == id);
          if (idx == -1) {
            complaints.insert(0, rep);
          } else {
            complaints[idx] = rep;
          }
          _complaintUpdatedAt[id] = ts;
          changed = true;
        }
      }
    }

    final rawSplit = data['splitConfig'];
    if (rawSplit is Map) {
      final ts = (rawSplit['updatedAt'] as num?)?.toInt() ?? 0;
      if (ts > _splitUpdatedAt) {
        mitraSplitPercent = (rawSplit['mitra'] as num?)?.toInt() ?? mitraSplitPercent;
        lpkSplitPercent = (rawSplit['lpk'] as num?)?.toInt() ?? lpkSplitPercent;
        platformSplitPercent = (rawSplit['platform'] as num?)?.toInt() ?? platformSplitPercent;
        _splitUpdatedAt = ts;
        changed = true;
      }
    }

    if (changed) {
      notifyListeners();
    }
  }

  static int max(int a, int b) => a >= b ? a : b;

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

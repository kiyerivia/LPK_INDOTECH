import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import '../services/ecosystem_sync_service.dart';

enum UserRole { siswa, mitra, admin }

enum AppFlavor { user, mitra, console, portal }

/// Jenis order yang diterima oleh mitra di lapangan.
enum ServiceCategory { drivingCourse, certificationTest }

extension ServiceCategoryInfo on ServiceCategory {
  String get label {
    switch (this) {
      case ServiceCategory.drivingCourse:
        return 'Belajar Mengemudi';
      case ServiceCategory.certificationTest:
        return 'Uji & Sertifikat';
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
  final bool isSanctioned;
  final String sanctionNote;

  const Instructor({
    required this.id,
    this.instructorCode = '',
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
    this.isSanctioned = false,
    this.sanctionNote = '',
  });

  Instructor copyWith({
    String? instructorCode,
    double? rating,
    int? reviews,
    int? sessionsCompleted,
    bool? isOnline,
    bool? isSanctioned,
    String? sanctionNote,
  }) {
    return Instructor(
      id: id,
      instructorCode: instructorCode ?? this.instructorCode,
      name: name,
      initial: initial,
      originDriver: originDriver,
      carModel: carModel,
      plateNumber: plateNumber,
      rating: rating ?? this.rating,
      reviews: reviews ?? this.reviews,
      distanceKm: distanceKm,
      etaMinutes: etaMinutes,
      transmissions: transmissions,
      experienceYears: experienceYears,
      sessionsCompleted: sessionsCompleted ?? this.sessionsCompleted,
      area: area,
      isOnline: isOnline ?? this.isOnline,
      dualBrakeVerified: dualBrakeVerified,
      mapX: mapX,
      mapY: mapY,
      isSanctioned: isSanctioned ?? this.isSanctioned,
      sanctionNote: sanctionNote ?? this.sanctionNote,
    );
  }

  Map<String, dynamic> toJson(int updatedAt) => {
    'id': id,
    'instructorCode': instructorCode,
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
    'isSanctioned': isSanctioned,
    'sanctionNote': sanctionNote,
    'updatedAt': updatedAt,
  };

  static Instructor fromJson(Map<String, dynamic> json) {
    return Instructor(
      id: json['id']?.toString() ?? '',
      instructorCode: json['instructorCode']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Instruktur',
      initial: json['initial']?.toString() ?? 'I',
      originDriver: json['originDriver']?.toString() ?? 'Instruktur LPK',
      carModel: json['carModel']?.toString() ?? 'Kendaraan LPK',
      plateNumber: json['plateNumber']?.toString() ?? '-',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviews: (json['reviews'] as num?)?.toInt() ?? 0,
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 2.5,
      etaMinutes: (json['etaMinutes'] as num?)?.toInt() ?? 8,
      transmissions:
          (json['transmissions'] as List?)?.map((e) => e.toString()).toList() ??
          const ['Manual', 'Matic'],
      experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 2,
      sessionsCompleted: (json['sessionsCompleted'] as num?)?.toInt() ?? 0,
      area: json['area']?.toString() ?? 'Purwokerto Utara',
      isOnline: json['isOnline'] as bool? ?? false,
      dualBrakeVerified: json['dualBrakeVerified'] as bool? ?? true,
      mapX: (json['mapX'] as num?)?.toDouble() ?? 0.5,
      mapY: (json['mapY'] as num?)?.toDouble() ?? 0.5,
      isSanctioned: json['isSanctioned'] as bool? ?? false,
      sanctionNote: json['sanctionNote']?.toString() ?? '',
    );
  }
}

/// Kategori paket pelatihan pada platform CIJ Driving.
enum PackageCategory { manual, matic, combo, sim }

extension PackageCategoryInfo on PackageCategory {
  String get label {
    switch (this) {
      case PackageCategory.manual:
        return 'Paket Manual';
      case PackageCategory.matic:
        return 'Paket Matic';
      case PackageCategory.combo:
        return 'Paket Combo';
      case PackageCategory.sim:
        return 'Pelatihan SIM';
    }
  }

  String get shortLabel {
    switch (this) {
      case PackageCategory.manual:
        return 'Manual';
      case PackageCategory.matic:
        return 'Matic';
      case PackageCategory.combo:
        return 'Combo';
      case PackageCategory.sim:
        return 'SIM';
    }
  }
}

class DrivingPackage {
  final String id;
  final String name;
  final PackageCategory category;
  final String transmissionTag;
  final String durationLabel;
  final String cardSummary;
  final String description;
  final int sessions;
  final int price;
  final List<String> features;
  final bool isPopular;

  const DrivingPackage({
    required this.id,
    required this.name,
    this.category = PackageCategory.manual,
    this.transmissionTag = 'Manual (MT)',
    required this.durationLabel,
    this.cardSummary = '',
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
      category: category,
      transmissionTag: transmissionTag,
      durationLabel: durationLabel,
      cardSummary: cardSummary,
      description: description,
      sessions: sessions,
      price: price ?? this.price,
      features: features,
      isPopular: isPopular,
    );
  }
}

class PlannedSession {
  final int sessionNumber;
  final DateTime date;
  final String timeSlot;
  final String area;

  const PlannedSession({
    required this.sessionNumber,
    required this.date,
    required this.timeSlot,
    required this.area,
  });

  PlannedSession copyWith({
    int? sessionNumber,
    DateTime? date,
    String? timeSlot,
    String? area,
  }) {
    return PlannedSession(
      sessionNumber: sessionNumber ?? this.sessionNumber,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      area: area ?? this.area,
    );
  }

  Map<String, dynamic> toJson() => {
    'sessionNumber': sessionNumber,
    'dateIso': date.toIso8601String(),
    'timeSlot': timeSlot,
    'area': area,
  };

  static PlannedSession fromJson(Map<String, dynamic> json) {
    return PlannedSession(
      sessionNumber: (json['sessionNumber'] as num?)?.toInt() ?? 1,
      date:
          DateTime.tryParse(json['dateIso']?.toString() ?? '') ??
          DateTime.now(),
      timeSlot: json['timeSlot']?.toString() ?? '08:00 - 10:00 WIB',
      area: json['area']?.toString() ?? 'Purwokerto Utara',
    );
  }
}

enum PayoutReviewStatus { locked, awaitingLpk, released, heldSanction }

enum NotificationSeverity { info, success, warning, danger }

class MitraNotification {
  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final NotificationSeverity severity;
  final String category;
  final List<String> audiences;

  const MitraNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.severity = NotificationSeverity.info,
    this.category = 'Sistem',
    this.audiences = const ['mitra'],
  });

  bool matchesRole(UserRole role) {
    if (audiences.contains('all')) return true;
    switch (role) {
      case UserRole.siswa:
        return audiences.contains('siswa');
      case UserRole.mitra:
        return audiences.contains('mitra');
      case UserRole.admin:
        return audiences.contains('admin') || audiences.contains('master');
    }
  }

  String get formattedDateTime {
    const months = [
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
    final hh = createdAt.hour.toString().padLeft(2, '0');
    final mm = createdAt.minute.toString().padLeft(2, '0');
    return '${createdAt.day} ${months[createdAt.month - 1]} ${createdAt.year} • $hh:$mm WIB';
  }

  MitraNotification copyWith({bool? isRead}) {
    return MitraNotification(
      id: id,
      title: title,
      message: message,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      severity: severity,
      category: category,
      audiences: audiences,
    );
  }

  Map<String, dynamic> toJson(int updatedAt) => {
    'id': id,
    'title': title,
    'message': message,
    'createdAtMs': createdAt.millisecondsSinceEpoch,
    'severity': severity.name,
    'category': category,
    'audiences': audiences,
    'updatedAt': updatedAt,
  };

  factory MitraNotification.fromJson(Map<String, dynamic> json) {
    final createdMs = (json['createdAtMs'] as num?)?.toInt();
    final rawAudiences = json['audiences'];
    final parsedAudiences = rawAudiences is List
        ? rawAudiences.map((e) => e.toString()).toList()
        : const <String>['mitra'];
    return MitraNotification(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      createdAt: createdMs != null
          ? DateTime.fromMillisecondsSinceEpoch(createdMs)
          : DateTime.now(),
      isRead: false,
      severity: NotificationSeverity.values.firstWhere(
        (s) => s.name == json['severity']?.toString(),
        orElse: () => NotificationSeverity.info,
      ),
      category: json['category']?.toString() ?? 'Sistem',
      audiences: parsedAudiences.isEmpty ? const ['mitra'] : parsedAudiences,
    );
  }
}

class BookingOrder {
  static const int maxReschedules = 3;
  static const int maxSessionsPerDay = 2;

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
  final int? studentRating;
  final double pickupLat;
  final double pickupLng;
  final double driverLat;
  final double driverLng;
  final String trackingNote;
  final List<PlannedSession> scheduledSessions;
  final int rescheduleCount;
  final PayoutReviewStatus payoutStatus;
  final String studentConductLabel;
  final String lpkReviewNote;
  final String sanctionTitle;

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
    this.studentRating,
    this.pickupLat = -7.4095,
    this.pickupLng = 109.2470,
    this.driverLat = -7.4198,
    this.driverLng = 109.2392,
    this.trackingNote = '',
    this.scheduledSessions = const [],
    this.rescheduleCount = 0,
    this.payoutStatus = PayoutReviewStatus.locked,
    this.studentConductLabel = '',
    this.lpkReviewNote = '',
    this.sanctionTitle = '',
  });

  int get remainingReschedules =>
      (maxReschedules - rescheduleCount).clamp(0, maxReschedules);

  double get liveDistanceKm {
    const earthRadiusKm = 6371.0;
    final dLat = (pickupLat - driverLat) * math.pi / 180.0;
    final dLng = (pickupLng - driverLng) * math.pi / 180.0;
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(driverLat * math.pi / 180.0) *
            math.cos(pickupLat * math.pi / 180.0) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    final km = earthRadiusKm * c;
    if (km.isNaN || km.isInfinite) return distanceKm;
    return double.parse(km.toStringAsFixed(1));
  }

  int get estimatedEtaMinutes {
    if (stage == TripStage.arrived ||
        stage == TripStage.training ||
        stage == TripStage.completed) {
      return 0;
    }
    final roadKm = liveDistanceKm * 1.3;
    return (roadKm / 26.0 * 60.0).ceil().clamp(2, 45);
  }

  BookingOrder copyWith({
    String? pickupAddress,
    DateTime? date,
    String? timeSlot,
    TripStage? stage,
    int? studentRating,
    double? pickupLat,
    double? pickupLng,
    double? driverLat,
    double? driverLng,
    String? trackingNote,
    List<PlannedSession>? scheduledSessions,
    int? rescheduleCount,
    PayoutReviewStatus? payoutStatus,
    String? studentConductLabel,
    String? lpkReviewNote,
    String? sanctionTitle,
  }) {
    return BookingOrder(
      id: id,
      serviceCategory: serviceCategory,
      studentName: studentName,
      studentPhone: studentPhone,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      destinationAddress: destinationAddress,
      distanceKm: distanceKm,
      instructorId: instructorId,
      instructorName: instructorName,
      carInfo: carInfo,
      transmission: transmission,
      packageName: packageName,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      totalPrice: totalPrice,
      mitraEarning: mitraEarning,
      sessionIndex: sessionIndex,
      totalSessions: totalSessions,
      stage: stage ?? this.stage,
      studentRating: studentRating ?? this.studentRating,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      driverLat: driverLat ?? this.driverLat,
      driverLng: driverLng ?? this.driverLng,
      trackingNote: trackingNote ?? this.trackingNote,
      scheduledSessions: scheduledSessions ?? this.scheduledSessions,
      rescheduleCount: rescheduleCount ?? this.rescheduleCount,
      payoutStatus: payoutStatus ?? this.payoutStatus,
      studentConductLabel: studentConductLabel ?? this.studentConductLabel,
      lpkReviewNote: lpkReviewNote ?? this.lpkReviewNote,
      sanctionTitle: sanctionTitle ?? this.sanctionTitle,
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
    'studentRating': studentRating,
    'pickupLat': pickupLat,
    'pickupLng': pickupLng,
    'driverLat': driverLat,
    'driverLng': driverLng,
    'trackingNote': trackingNote,
    'scheduledSessions': scheduledSessions.map((s) => s.toJson()).toList(),
    'rescheduleCount': rescheduleCount,
    'payoutStatus': payoutStatus.name,
    'studentConductLabel': studentConductLabel,
    'lpkReviewNote': lpkReviewNote,
    'sanctionTitle': sanctionTitle,
    'updatedAt': updatedAt,
  };

  static BookingOrder fromJson(Map<String, dynamic> json) {
    final catName = json['serviceCategory']?.toString() ?? 'drivingCourse';
    final stageName = json['stage']?.toString() ?? 'pending';
    final payoutName = json['payoutStatus']?.toString() ?? 'locked';
    final rawSessions = json['scheduledSessions'];
    final sessions = <PlannedSession>[];
    if (rawSessions is List) {
      for (final s in rawSessions) {
        if (s is Map) {
          sessions.add(PlannedSession.fromJson(Map<String, dynamic>.from(s)));
        }
      }
    }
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
      date:
          DateTime.tryParse(json['dateIso']?.toString() ?? '') ??
          DateTime.now(),
      timeSlot: json['timeSlot']?.toString() ?? '09:00 - 11:00 WIB',
      totalPrice: (json['totalPrice'] as num?)?.toInt() ?? 0,
      mitraEarning: (json['mitraEarning'] as num?)?.toInt() ?? 0,
      sessionIndex: (json['sessionIndex'] as num?)?.toInt() ?? 1,
      totalSessions: (json['totalSessions'] as num?)?.toInt() ?? 1,
      stage: TripStage.values.firstWhere(
        (s) => s.name == stageName,
        orElse: () => TripStage.pending,
      ),
      studentRating: (json['studentRating'] as num?)?.toInt(),
      pickupLat: (json['pickupLat'] as num?)?.toDouble() ?? -7.4095,
      pickupLng: (json['pickupLng'] as num?)?.toDouble() ?? 109.2470,
      driverLat: (json['driverLat'] as num?)?.toDouble() ?? -7.4198,
      driverLng: (json['driverLng'] as num?)?.toDouble() ?? 109.2392,
      trackingNote: json['trackingNote']?.toString() ?? '',
      scheduledSessions: sessions,
      rescheduleCount: (json['rescheduleCount'] as num?)?.toInt() ?? 0,
      payoutStatus: PayoutReviewStatus.values.firstWhere(
        (p) => p.name == payoutName,
        orElse: () => PayoutReviewStatus.locked,
      ),
      studentConductLabel: json['studentConductLabel']?.toString() ?? '',
      lpkReviewNote: json['lpkReviewNote']?.toString() ?? '',
      sanctionTitle: json['sanctionTitle']?.toString() ?? '',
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
    String? subtitle,
    bool? completed,
    int? score,
    String? instructorNotes,
  }) {
    return CurriculumModule(
      id: id,
      title: title,
      subtitle: subtitle ?? this.subtitle,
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
    return PendingMitra(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Mitra',
      phone: json['phone']?.toString() ?? '-',
      driverBackground:
          json['driverBackground']?.toString() ?? 'Instruktur LPK',
      simType: json['simType']?.toString() ?? 'SIM A Aktif',
      carInfo: json['carInfo']?.toString() ?? '-',
      area: json['area']?.toString() ?? 'Purwokerto Utara',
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

class SimExamCertificate {
  final String id;
  final String certificateNumber;
  final String simPackageId;
  final String simName;
  final String participantName;
  final String nik;
  final String phone;
  final String address;
  final int score;
  final int correctAnswers;
  final int totalQuestions;
  final int pricePaid;
  final String paymentMethod;
  final String issuedDateLabel;

  const SimExamCertificate({
    required this.id,
    required this.certificateNumber,
    required this.simPackageId,
    required this.simName,
    required this.participantName,
    required this.nik,
    required this.phone,
    required this.address,
    required this.score,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.pricePaid,
    required this.paymentMethod,
    required this.issuedDateLabel,
  });

  Map<String, dynamic> toJson(int updatedAt) => {
    'id': id,
    'certificateNumber': certificateNumber,
    'simPackageId': simPackageId,
    'simName': simName,
    'participantName': participantName,
    'nik': nik,
    'phone': phone,
    'address': address,
    'score': score,
    'correctAnswers': correctAnswers,
    'totalQuestions': totalQuestions,
    'pricePaid': pricePaid,
    'paymentMethod': paymentMethod,
    'issuedDateLabel': issuedDateLabel,
    'updatedAt': updatedAt,
  };

  static SimExamCertificate fromJson(Map<String, dynamic> json) {
    return SimExamCertificate(
      id: json['id']?.toString() ?? '',
      certificateNumber: json['certificateNumber']?.toString() ?? '-',
      simPackageId: json['simPackageId']?.toString() ?? 'PKG-SIM-A',
      simName: json['simName']?.toString() ?? 'SIM A',
      participantName: json['participantName']?.toString() ?? 'Peserta',
      nik: json['nik']?.toString() ?? '-',
      phone: json['phone']?.toString() ?? '-',
      address: json['address']?.toString() ?? '-',
      score: (json['score'] as num?)?.toInt() ?? 0,
      correctAnswers: (json['correctAnswers'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 10,
      pricePaid: (json['pricePaid'] as num?)?.toInt() ?? 0,
      paymentMethod: json['paymentMethod']?.toString() ?? 'QRIS Instan',
      issuedDateLabel: json['issuedDateLabel']?.toString() ?? '-',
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

  static const Map<String, ({double lat, double lng})> areaCoordinates = {
    'Purwokerto Utara': (lat: -7.4095, lng: 109.2470),
    'Purwokerto Timur': (lat: -7.4244, lng: 109.2485),
    'Purwokerto Selatan': (lat: -7.4455, lng: 109.2398),
    'Purwokerto Barat': (lat: -7.4260, lng: 109.2220),
    'Sokaraja': (lat: -7.4565, lng: 109.2896),
    'Baturraden': (lat: -7.3133, lng: 109.2286),
  };

  static ({double lat, double lng}) coordsForArea(String area) =>
      areaCoordinates[area] ?? const (lat: -7.4244, lng: 109.2396);

  EcosystemSyncService? _syncService;
  int _lastTs = 0;
  final Map<String, int> _instructorUpdatedAt = {};
  final Map<String, int> _pendingMitraUpdatedAt = {};
  final Map<String, int> _orderUpdatedAt = {};
  final Map<String, int> _moduleUpdatedAt = {};
  final Map<String, int> _corporateUpdatedAt = {};
  final Map<String, int> _complaintUpdatedAt = {};
  final Map<String, int> _simCertUpdatedAt = {};
  final Map<String, int> _notificationUpdatedAt = {};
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
      simCertificates.isNotEmpty ||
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
  int mitraWalletBalance = 0;
  int mitraMonthlySessions = 0;

  Instructor? get currentMitraInstructor {
    if (userName.isEmpty) return null;
    final idx = instructors.indexWhere(
      (i) => i.name.toLowerCase() == userName.toLowerCase(),
    );
    return idx == -1 ? null : instructors[idx];
  }

  double get mitraRating => currentMitraInstructor?.rating ?? 0.0;
  int get mitraReviews => currentMitraInstructor?.reviews ?? 0;

  final List<Instructor> instructors = [];

  // Paket pelatihan mengemudi (Manual, Matic, Combo) dan persiapan SIM semua golongan
  final List<DrivingPackage> packages = [
    // --- PAKET MANUAL ---
    const DrivingPackage(
      id: 'PKG-MAN-BASIC',
      name: 'Basic',
      category: PackageCategory.manual,
      transmissionTag: 'Manual (MT)',
      durationLabel: '4x Latihan',
      cardSummary:
          'Olah kopling, perpindahan gigi halus, dan kendali setir yang aman.',
      description:
          'Program dasar bagi pemula untuk melancarkan olah kopling, perpindahan persneling halus, keseimbangan gas-rem, serta kontrol kemudi di jalan beraspal dengan pendampingan instruktur berstandar LPK.',
      sessions: 4,
      price: 450000,
      features: [
        '4x latihan (@ 120 menit)',
        'Teknik kopling & kendali setir',
        'Jemput lokasi + armada rem ganda',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-MAN-REG',
      name: 'Regular',
      category: PackageCategory.manual,
      transmissionTag: 'Manual (MT)',
      durationLabel: '6x Latihan',
      cardSummary:
          'Refleks harian di tanjakan, putar balik, dan arus lalu lintas kota.',
      description:
          'Kurikulum menengah untuk membentuk refleks berkendara harian di jalan raya: teknik stop-and-go di tanjakan, putar balik aman, parkir seri-serong, dan adaptasi kepadatan lalu lintas kota.',
      sessions: 6,
      price: 650000,
      isPopular: true,
      features: [
        '6x latihan (@ 120 menit)',
        'Tanjakan & arus padat kota',
        'Parkir seri & rapor evaluasi LPK',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-MAN-ADV',
      name: 'Advance',
      category: PackageCategory.manual,
      transmissionTag: 'Manual (MT)',
      durationLabel: '10x Latihan',
      cardSummary:
          'Defensive driving, parkir paralel sempit, dan rute antarkota.',
      description:
          'Pemantapan teknik defensive driving, parkir paralel ruang sempit, pengendalian kecepatan di jalur cepat/tol, serta efisiensi berkendara jarak jauh lengkap dengan E-Sertifikat Kompetensi LPK.',
      sessions: 10,
      price: 1050000,
      features: [
        '10x latihan (@ 120 menit)',
        'Parkir paralel & rute antarkota',
        'E-Sertifikat Kompetensi LPK',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-MAN-MAHIR',
      name: 'Mahir',
      category: PackageCategory.manual,
      transmissionTag: 'Manual (MT)',
      durationLabel: '20x Latihan',
      cardSummary:
          'Kurikulum intensif sampai mandiri penuh di segala kondisi jalan.',
      description:
          'Pembinaan intensif dari nol hingga mahir mandiri penuh: simulasi berkendara malam hari, kondisi hujan, manajemen titik buta tinggi, rute ekstrem, dan standar kelayakan driver profesional.',
      sessions: 20,
      price: 1950000,
      features: [
        '20x latihan (@ 120 menit)',
        'Simulasi malam, hujan & tanjakan',
        'E-Sertifikat + persiapan SIM A',
      ],
    ),

    // --- PAKET MATIC ---
    const DrivingPackage(
      id: 'PKG-MAT-BASIC',
      name: 'Basic',
      category: PackageCategory.matic,
      transmissionTag: 'Matic (AT)',
      durationLabel: '4x Latihan',
      cardSummary:
          'Adaptasi tuas otomatis D-R-N-L dan pengereman halus di kemacetan.',
      description:
          'Program awal mengenal karakter transmisi otomatis AT/CVT, koordinasi pedal kanan yang presisi, penggunaan tuas D-R-N-L, serta teknik pengereman lembut agar nyaman di kemacetan.',
      sessions: 4,
      price: 475000,
      features: [
        '4x latihan (@ 120 menit)',
        'Tuas AT/CVT & engine brake',
        'Jemput lokasi + armada rem ganda',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-MAT-REG',
      name: 'Regular',
      category: PackageCategory.matic,
      transmissionTag: 'Matic (AT)',
      durationLabel: '6x Latihan',
      cardSummary:
          'Mobilitas harian matic, kontrol tanjakan mode L/S, dan salip aman.',
      description:
          'Pelatihan matic untuk mobilitas kerja maupun keluarga: menjaga jarak aman di arus padat, manuver mendahului, kontrol tanjakan curam mode L/S tanpa selip, serta parkir spion dan kamera mundur.',
      sessions: 6,
      price: 700000,
      isPopular: true,
      features: [
        '6x latihan (@ 120 menit)',
        'Tanjakan mode L/S tanpa selip',
        'Parkir spion & rapor evaluasi LPK',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-MAT-ADV',
      name: 'Advance',
      category: PackageCategory.matic,
      transmissionTag: 'Matic (AT)',
      durationLabel: '10x Latihan',
      cardSummary:
          'Penguasaan matic penuh untuk rute kota, paralel, dan jalur cepat.',
      description:
          'Penguasaan kendaraan matic untuk perjalanan dalam dan luar kota: teknik parkir paralel di area terbatas, membaca blind spot lalu lintas padat, etika jalan raya, hingga rute kecepatan tinggi.',
      sessions: 10,
      price: 1100000,
      features: [
        '10x latihan (@ 120 menit)',
        'Defensive driving & rute tol',
        'E-Sertifikat Kompetensi LPK',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-MAT-MAHIR',
      name: 'Mahir',
      category: PackageCategory.matic,
      transmissionTag: 'Matic (AT)',
      durationLabel: '20x Latihan',
      cardSummary:
          'Pembinaan matic menyeluruh hingga siap berkendara profesional.',
      description:
          'Program komprehensif transmisi matic dari pemula hingga siap mandiri dalam segala cuaca, berkendara malam hari, jalan lingkungan sempit, serta standar kerja driver eksekutif maupun keluarga.',
      sessions: 20,
      price: 2050000,
      features: [
        '20x latihan (@ 120 menit)',
        'Rute malam, hujan & gang sempit',
        'E-Sertifikat + persiapan SIM A',
      ],
    ),

    // --- PAKET COMBO (MANUAL + MATIC) ---
    const DrivingPackage(
      id: 'PKG-COMBO-1',
      name: 'Combo 1',
      category: PackageCategory.combo,
      transmissionTag: '10x Manual + 5x Matic',
      durationLabel: '10x Manual + 5x Matic',
      cardSummary:
          'Kuasai 10x transmisi Manual lebih dulu, lalu adaptasi 5x Matic.',
      description:
          'Kombinasi terstruktur menguasai mekanik kopling manual sebanyak 10 sesi terlebih dahulu lalu bertransisi ke 5 sesi transmisi matic sehingga mahir membawa dua tipe kendaraan sekaligus.',
      sessions: 15,
      price: 1500000,
      isPopular: true,
      features: [
        '10x Manual + 5x Matic (15 sesi)',
        'Armada MT & AT ber-rem ganda',
        'Rapor evaluasi + sertifikat LPK',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-COMBO-2',
      name: 'Combo 2',
      category: PackageCategory.combo,
      transmissionTag: '10x Manual + 10x Matic',
      durationLabel: '10x Manual + 10x Matic',
      cardSummary: 'Master dua transmisi seimbang: 10x Manual dan 10x Matic.',
      description:
          'Paket master dua transmisi seimbang (10 sesi Manual dan 10 sesi Matic) hingga tingkat mahir di rute kota, tanjakan ekstrem, dan jalan cepat. Cocok untuk calon driver profesional dan keluarga multi-mobil.',
      sessions: 20,
      price: 1950000,
      features: [
        '10x Manual + 10x Matic (20 sesi)',
        'Rute kota, tanjakan & jalan cepat',
        'E-Sertifikat + bimbingan uji SIM',
      ],
    ),

    // --- PAKET PELATIHAN SIM (TERPISAH PER GOLONGAN, KHUSUS UJI SOAL TEORI + E-SERTIFIKAT) ---
    const DrivingPackage(
      id: 'PKG-SIM-C',
      name: 'SIM C',
      category: PackageCategory.sim,
      transmissionTag: 'Sepeda Motor ≤ 250 cc',
      durationLabel: 'Uji Teori + E-Sertifikat',
      description:
          'Pelatihan dan ujian soal teori lalu lintas khusus sepeda motor berkapasitas hingga 250 cc. Setelah lulus mengerjakan soal, peserta langsung mendapatkan E-Sertifikat LPK untuk dibawa ke Satpas SIM.',
      sessions: 1,
      price: 150000,
      features: [
        'Registrasi peserta (Nama, NIK & alamat sesuai e-KTP)',
        'Bank soal & ujian teori resmi SIM C (≤ 250 cc)',
        'Terbit E-Sertifikat LPK resmi untuk pengurusan ke Satpas',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-SIM-C1',
      name: 'SIM C1',
      category: PackageCategory.sim,
      transmissionTag: 'Motor Besar (Moge) > 250 cc',
      durationLabel: 'Uji Teori + E-Sertifikat',
      description:
          'Pelatihan dan ujian soal teori khusus pengendara motor besar (moge) roda dua berkapasitas di atas 250 cc hingga 500+ cc. Lulus uji teori langsung terbit E-Sertifikat LPK untuk berkas ke Satpas SIM.',
      sessions: 1,
      price: 200000,
      features: [
        'Registrasi peserta (Nama, NIK & alamat sesuai e-KTP)',
        'Bank soal & ujian teori khusus motor besar SIM C1 (> 250 cc)',
        'Terbit E-Sertifikat LPK resmi untuk pengurusan ke Satpas',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-SIM-A',
      name: 'SIM A',
      category: PackageCategory.sim,
      transmissionTag: 'Mobil Penumpang Pribadi',
      durationLabel: 'Uji Teori + E-Sertifikat',
      description:
          'Pelatihan dan ujian soal teori peraturan lalu lintas untuk pengemudi mobil penumpang pribadi. Fokus pengerjaan soal teori hingga lulus dan otomatis menerbitkan E-Sertifikat LPK siap bawa ke Satpas.',
      sessions: 1,
      price: 225000,
      isPopular: true,
      features: [
        'Registrasi peserta (Nama, NIK & alamat sesuai e-KTP)',
        'Bank soal & ujian teori peraturan lalu lintas SIM A',
        'Terbit E-Sertifikat LPK resmi untuk pengurusan ke Satpas',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-SIM-AU',
      name: 'SIM A Umum',
      category: PackageCategory.sim,
      transmissionTag: 'Driver Online & Angkutan Umum',
      durationLabel: 'Uji Teori + E-Sertifikat',
      description:
          'Pelatihan dan ujian soal teori khusus pengemudi angkutan penumpang umum, travel, dan taksi online. Mencakup soal keselamatan penumpang, regulasi angkutan umum, dan terbit E-Sertifikat LPK.',
      sessions: 1,
      price: 275000,
      features: [
        'Registrasi peserta (Nama, NIK & alamat sesuai e-KTP)',
        'Bank soal & ujian teori standar driver angkutan umum SIM A Umum',
        'Terbit E-Sertifikat LPK resmi untuk pengurusan ke Satpas',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-SIM-B1',
      name: 'SIM B1',
      category: PackageCategory.sim,
      transmissionTag: 'Niaga, Box & Minibus Pribadi (> 3.500 kg)',
      durationLabel: 'Uji Teori + E-Sertifikat',
      description:
          'Pelatihan dan ujian soal teori untuk pengemudi kendaraan bermotor pribadi dengan bobot di atas 3.500 kg (mobil boks, pikap besar, minibus). Lulus soal langsung terbit E-Sertifikat LPK.',
      sessions: 1,
      price: 350000,
      features: [
        'Registrasi peserta (Nama, NIK & alamat sesuai e-KTP)',
        'Bank soal & ujian teori muatan, dimensi & rambu SIM B1',
        'Terbit E-Sertifikat LPK resmi untuk pengurusan ke Satpas',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-SIM-B1U',
      name: 'SIM B1 Umum',
      category: PackageCategory.sim,
      transmissionTag: 'Angkutan Barang & Bus Umum (> 3.500 kg)',
      durationLabel: 'Uji Teori + E-Sertifikat',
      description:
          'Pelatihan dan ujian soal teori khusus pengemudi bus dan angkutan barang umum di atas 3.500 kg. Materi soal meliputi regulasi angkutan logistik, keselamatan penumpang, dan E-Sertifikat LPK.',
      sessions: 1,
      price: 400000,
      features: [
        'Registrasi peserta (Nama, NIK & alamat sesuai e-KTP)',
        'Bank soal & ujian teori keselamatan logistik & bus SIM B1 Umum',
        'Terbit E-Sertifikat LPK resmi untuk pengurusan ke Satpas',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-SIM-B2',
      name: 'SIM B2',
      category: PackageCategory.sim,
      transmissionTag: 'Alat Berat & Truk Gandeng Pribadi',
      durationLabel: 'Uji Teori + E-Sertifikat',
      description:
          'Pelatihan dan ujian soal teori khusus pengemudi kendaraan alat berat, truk penarik, dan kendaraan gandengan pribadi. Selesai mengerjakan soal teori langsung terbit E-Sertifikat LPK.',
      sessions: 1,
      price: 475000,
      features: [
        'Registrasi peserta (Nama, NIK & alamat sesuai e-KTP)',
        'Bank soal & ujian teori alat berat & kendaraan gandeng SIM B2',
        'Terbit E-Sertifikat LPK resmi untuk pengurusan ke Satpas',
      ],
    ),
    const DrivingPackage(
      id: 'PKG-SIM-B2U',
      name: 'SIM B2 Umum',
      category: PackageCategory.sim,
      transmissionTag: 'Truk Berat, Kontainer & Gandengan Umum',
      durationLabel: 'Uji Teori + E-Sertifikat',
      description:
          'Pelatihan dan ujian soal teori khusus pengemudi angkutan barang berat umum, tronton, kontainer, dan truk gandeng komersial. Lulus ujian soal langsung terbit E-Sertifikat LPK untuk Satpas.',
      sessions: 1,
      price: 550000,
      features: [
        'Registrasi peserta (Nama, NIK & alamat sesuai e-KTP)',
        'Bank soal & ujian teori regulasi angkutan berat komersial SIM B2 Umum',
        'Terbit E-Sertifikat LPK resmi untuk pengurusan ke Satpas',
      ],
    ),
  ];

  List<DrivingPackage> packagesByCategory(PackageCategory category) =>
      packages.where((p) => p.category == category).toList();

  List<DrivingPackage> get simPackages =>
      packagesByCategory(PackageCategory.sim);

  final List<BookingOrder> orders = [];

  final List<CurriculumModule> modules = [
    const CurriculumModule(
      id: 'MOD-1',
      title: 'Pertemuan 1',
      subtitle: '',
      completed: false,
    ),
    const CurriculumModule(
      id: 'MOD-2',
      title: 'Pertemuan 2',
      subtitle: '',
      completed: false,
    ),
    const CurriculumModule(
      id: 'MOD-3',
      title: 'Pertemuan 3',
      subtitle: '',
      completed: false,
    ),
    const CurriculumModule(
      id: 'MOD-4',
      title: 'Pertemuan 4',
      subtitle: '',
      completed: false,
    ),
    const CurriculumModule(
      id: 'MOD-5',
      title: 'Pertemuan 5',
      subtitle: '',
      completed: false,
    ),
  ];

  final List<PendingMitra> pendingMitras = [];
  final List<GraduationRecord> graduations = [];
  final List<SimExamCertificate> simCertificates = [];
  final List<WalletTransaction> walletTransactions = [];
  final List<CorporateTrainingRequest> corporateRequests = [];
  final List<ComplaintReport> complaints = [];
  final List<MitraNotification> notifications = [
    MitraNotification(
      id: 'NTF-INIT-1',
      title: 'Standar Pencairan & Keamanan LPK Aktif',
      message:
          'Dana kursus akan otomatis cair ke Dompet Mitra setelah laporan hasil pelatihan dikonfirmasi Admin LPK & rating siswa dinyatakan baik.',
      createdAt: DateTime.now(),
      isRead: false,
      severity: NotificationSeverity.info,
      category: 'Sistem',
      audiences: const ['mitra'],
    ),
    MitraNotification(
      id: 'NTF-INIT-SISWA-1',
      title: 'Selamat Datang di CIJ Driving',
      message:
          'Order kursus, pantauan instruktur OTW real-time, rapor per pertemuan, dan e-sertifikat resmi LPK terhubung langsung di sini.',
      createdAt: DateTime.now(),
      isRead: false,
      severity: NotificationSeverity.info,
      category: 'Sistem',
      audiences: const ['siswa'],
    ),
    MitraNotification(
      id: 'NTF-INIT-ADMIN-1',
      title: 'Pusat Kendali & Audit LPK Aktif',
      message:
          'Order siswa baru, verifikasi KYC mitra, evaluasi pertemuan, rating/sanksi, dan pencairan dana tersinkron otomatis antar aplikasi.',
      createdAt: DateTime.now(),
      isRead: false,
      severity: NotificationSeverity.info,
      category: 'Sistem',
      audiences: const ['admin', 'master'],
    ),
  ];

  List<MitraNotification> notificationsForRole(UserRole role) =>
      notifications.where((n) => n.matchesRole(role)).toList();

  List<MitraNotification> get currentNotifications =>
      notificationsForRole(currentRole);

  int unreadCountForRole(UserRole role) =>
      notifications.where((n) => n.matchesRole(role) && !n.isRead).length;

  int get unreadNotificationCount => unreadCountForRole(currentRole);

  void addAppNotification({
    required String title,
    required String message,
    NotificationSeverity severity = NotificationSeverity.info,
    String category = 'Sistem',
    List<String> audiences = const ['all'],
    String? customId,
  }) {
    final id = customId ?? 'NTF-${_nextTs()}-${notifications.length}';
    if (notifications.any((n) => n.id == id)) return;
    notifications.insert(
      0,
      MitraNotification(
        id: id,
        title: title,
        message: message,
        createdAt: DateTime.now(),
        isRead: false,
        severity: severity,
        category: category,
        audiences: audiences,
      ),
    );
    _notificationUpdatedAt[id] = _nextTs();
  }

  void addMitraNotification({
    required String title,
    required String message,
    NotificationSeverity severity = NotificationSeverity.info,
    String category = 'Sistem',
    String? customId,
  }) {
    addAppNotification(
      customId: customId,
      title: title,
      message: message,
      severity: severity,
      category: category,
      audiences: const ['mitra'],
    );
  }

  void markNotificationRead(String id) {
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx == -1) return;
    notifications[idx] = notifications[idx].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    bool changed = false;
    for (var i = 0; i < notifications.length; i++) {
      if (notifications[i].matchesRole(currentRole) &&
          !notifications[i].isRead) {
        notifications[i] = notifications[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  final List<ServiceAreaConfig> serviceAreas = [
    const ServiceAreaConfig(
      name: 'Purwokerto Utara',
      activeDrivers: 0,
      active: true,
    ),
    const ServiceAreaConfig(
      name: 'Purwokerto Timur',
      activeDrivers: 0,
      active: true,
    ),
    const ServiceAreaConfig(
      name: 'Purwokerto Selatan',
      activeDrivers: 0,
      active: true,
    ),
    const ServiceAreaConfig(
      name: 'Purwokerto Barat',
      activeDrivers: 0,
      active: true,
    ),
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

  bool _isVerifiedSeedMitra(String email) {
    final clean = email.trim().toLowerCase();
    return clean == 'mitra@lpk-cij.id';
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
      if (inst.instructorCode.isNotEmpty) {
        mitraInstructorCode = inst.instructorCode;
      }
      if (inst.isOnline != online) {
        instructors[existingIdx] = inst.copyWith(isOnline: online);
        _instructorUpdatedAt[inst.id] = _nextTs();
      }
      return;
    }

    if (!_isVerifiedSeedMitra(email)) return;

    final inst = Instructor(
      id: 'MIT-001',
      instructorCode: 'INS-001',
      name: name,
      initial: name.trim().isNotEmpty
          ? name.trim().split(' ').take(2).map((w) => w[0].toUpperCase()).join()
          : 'M',
      originDriver: 'Instruktur Terverifikasi LPK',
      carModel: 'Daihatsu Xenia',
      plateNumber: 'R 1029 AB',
      rating: 4.9,
      reviews: 8,
      distanceKm: 1.8,
      etaMinutes: 6,
      transmissions: const ['Manual', 'Matic'],
      experienceYears: 6,
      sessionsCompleted: 8,
      area: 'Purwokerto Utara',
      isOnline: online,
      dualBrakeVerified: true,
      mapX: 0.46,
      mapY: 0.64,
    );
    instructors.add(inst);
    _instructorUpdatedAt[inst.id] = _nextTs();
    mitraCarInfo = '${inst.carModel} - ${inst.plateNumber}';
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
        if (userName.isNotEmpty &&
            inst.name.toLowerCase() == userName.toLowerCase()) {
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

  /// Dana pembayaran siswa yang masih ditahan (escrow), baik kursus berjalan,
  /// menunggu konfirmasi Admin LPK, maupun tertahan karena sanksi.
  int get mitraEscrowBalance => orders
      .where(
        (o) =>
            o.stage != TripStage.rejected &&
            o.payoutStatus != PayoutReviewStatus.released,
      )
      .fold<int>(0, (sum, o) => sum + o.mitraEarning);

  int get mitraAwaitingLpkBalance => orders
      .where(
        (o) =>
            o.stage == TripStage.completed &&
            o.payoutStatus == PayoutReviewStatus.awaitingLpk,
      )
      .fold<int>(0, (sum, o) => sum + o.mitraEarning);

  int get mitraHeldSanctionBalance => orders
      .where((o) => o.payoutStatus == PayoutReviewStatus.heldSanction)
      .fold<int>(0, (sum, o) => sum + o.mitraEarning);

  String? get activeMitraSanctionNote {
    final inst = currentMitraInstructor;
    if (inst != null && (inst.isSanctioned || inst.sanctionNote.isNotEmpty)) {
      return inst.sanctionNote.isNotEmpty
          ? inst.sanctionNote
          : 'Akun dalam peninjauan sanksi oleh Admin LPK.';
    }
    final held = orders.where(
      (o) => o.payoutStatus == PayoutReviewStatus.heldSanction,
    );
    if (held.isNotEmpty) {
      final first = held.first;
      return first.sanctionTitle.isNotEmpty
          ? first.sanctionTitle
          : 'Dana ditahan menunggu investigasi rating/etika.';
    }
    return null;
  }

  bool get hasOngoingCourse => orders.any(
    (o) => o.stage != TripStage.completed && o.stage != TripStage.rejected,
  );

  /// Saldo baru bisa dicairkan ke rekening bank setelah laporan dikonfirmasi LPK
  /// dan saldo mitra siap cair minimal Rp 50.000.
  bool get canWithdrawMitraWallet =>
      mitraWalletBalance >= 50000 &&
      !(currentMitraInstructor?.isSanctioned ?? false);

  void toggleMitraOnline(bool val) {
    if (val && (currentMitraInstructor?.isSanctioned ?? false)) {
      mitraIsOnline = false;
      addMitraNotification(
        title: 'Radar Diblokir Karena Sanksi',
        message:
            'Akun sedang menjalani sanksi LPK: ${currentMitraInstructor?.sanctionNote ?? 'Evaluasi etika & rating'}.',
        severity: NotificationSeverity.danger,
        category: 'Sanksi',
      );
      _notifyChanged();
      return;
    }
    mitraIsOnline = val;
    bool updatedAny = false;
    for (int i = 0; i < instructors.length; i++) {
      final inst = instructors[i];
      if (userName.isNotEmpty &&
          inst.name.toLowerCase() == userName.toLowerCase()) {
        instructors[i] = inst.copyWith(isOnline: val);
        _instructorUpdatedAt[inst.id] = _nextTs();
        updatedAny = true;
      }
    }
    if (!updatedAny && userName.isNotEmpty && _isVerifiedSeedMitra(userEmail)) {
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
    double? pickupLat,
    double? pickupLng,
    List<PlannedSession> plannedSessions = const [],
  }) {
    final finalPrice = customTotalPrice ?? package.price;
    final mitraTotalShare = (finalPrice * mitraSplitPercent / 100).round();
    final studentBase = coordsForArea(
      plannedSessions.isNotEmpty ? plannedSessions.first.area : studentLocation,
    );
    final driverBase = coordsForArea(instructor.area);
    final pLat = pickupLat ?? studentBase.lat;
    final pLng = pickupLng ?? studentBase.lng;
    final dLat = (driverBase.lat == pLat && driverBase.lng == pLng)
        ? pLat - 0.0112 + (instructor.mapY - 0.5) * 0.008
        : driverBase.lat + (instructor.mapY - 0.5) * 0.006;
    final dLng = (driverBase.lat == pLat && driverBase.lng == pLng)
        ? pLng - 0.0094 + (instructor.mapX - 0.5) * 0.008
        : driverBase.lng + (instructor.mapX - 0.5) * 0.006;
    final effectiveSessions = plannedSessions.isNotEmpty
        ? plannedSessions
        : [
            PlannedSession(
              sessionNumber: 1,
              date: date,
              timeSlot: timeSlot,
              area: studentLocation,
            ),
          ];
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
      packageName: serviceCategory == ServiceCategory.certificationTest
          ? package.name
          : (package.category == PackageCategory.manual ||
                package.category == PackageCategory.matic)
          ? '${package.name} (${package.category.shortLabel})'
          : package.name,
      date: effectiveSessions.first.date,
      timeSlot: effectiveSessions.first.timeSlot,
      totalPrice: finalPrice,
      mitraEarning: mitraTotalShare,
      sessionIndex: 1,
      totalSessions: serviceCategory == ServiceCategory.certificationTest
          ? 1
          : package.sessions,
      stage: TripStage.pending,
      pickupLat: pLat,
      pickupLng: pLng,
      driverLat: double.parse(dLat.toStringAsFixed(5)),
      driverLng: double.parse(dLng.toStringAsFixed(5)),
      trackingNote: 'Menunggu konfirmasi mitra',
      scheduledSessions: effectiveSessions,
      rescheduleCount: 0,
    );
    orders.insert(0, newOrder);
    addMitraNotification(
      customId: 'NTF-ORD-${newOrder.id}',
      title: 'Order Baru dari ${newOrder.studentName}',
      message:
          '${newOrder.packageName} • ${newOrder.pickupAddress} (+Rp ${newOrder.mitraEarning})',
      severity: NotificationSeverity.info,
      category: 'Order',
    );
    addAppNotification(
      customId: 'NTF-SISWA-ORD-${newOrder.id}',
      title: 'Pesanan Terkirim ke ${instructor.name}',
      message:
          '${newOrder.packageName} • Menunggu konfirmasi mitra (${newOrder.timeSlot}).',
      severity: NotificationSeverity.info,
      category: 'Order',
      audiences: const ['siswa'],
    );
    addAppNotification(
      customId: 'NTF-ADMIN-ORD-${newOrder.id}',
      title: 'Order Baru: ${newOrder.studentName}',
      message:
          '${newOrder.packageName} bersama ${instructor.name} (Rp ${newOrder.totalPrice}).',
      severity: NotificationSeverity.info,
      category: 'Order',
      audiences: const ['admin', 'master'],
    );
    _orderUpdatedAt[newOrder.id] = _nextTs();
    _notifyChanged(sync: true);
  }

  /// Validates and reschedules one planned session on an active booking order.
  /// Returns null on success, or a human-readable Indonesian error message.
  String? rescheduleOrderSession({
    required String orderId,
    required int sessionIndex,
    required DateTime newDate,
    required String newTimeSlot,
    required String newArea,
  }) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return 'Order tidak ditemukan.';
    final order = orders[idx];
    if (order.rescheduleCount >= BookingOrder.maxReschedules) {
      return 'Batas maksimal perubahan jadwal (${BookingOrder.maxReschedules}x) sudah tercapai.';
    }

    final sessions = order.scheduledSessions.isNotEmpty
        ? List<PlannedSession>.from(order.scheduledSessions)
        : [
            PlannedSession(
              sessionNumber: 1,
              date: order.date,
              timeSlot: order.timeSlot,
              area: studentLocation,
            ),
          ];
    if (sessionIndex < 0 || sessionIndex >= sessions.length) {
      return 'Sesi latihan tidak valid.';
    }

    int sameDayCount = 0;
    for (var i = 0; i < sessions.length; i++) {
      if (i == sessionIndex) continue;
      final s = sessions[i];
      final sameDay =
          s.date.year == newDate.year &&
          s.date.month == newDate.month &&
          s.date.day == newDate.day;
      if (sameDay) {
        sameDayCount++;
        if (s.timeSlot == newTimeSlot) {
          return 'Jam $newTimeSlot di tanggal tersebut sudah dipakai sesi #${s.sessionNumber}.';
        }
      }
    }
    if (sameDayCount >= BookingOrder.maxSessionsPerDay) {
      return 'Maksimal ${BookingOrder.maxSessionsPerDay} kali latihan dalam 1 hari.';
    }

    sessions[sessionIndex] = sessions[sessionIndex].copyWith(
      date: newDate,
      timeSlot: newTimeSlot,
      area: newArea,
    );

    final firstSession = sessions.first;
    final areaCoords = coordsForArea(firstSession.area);
    orders[idx] = order.copyWith(
      date: firstSession.date,
      timeSlot: firstSession.timeSlot,
      pickupAddress: sessionIndex == 0
          ? '$newArea (${order.pickupAddress.split('(').first.trim()})'
          : order.pickupAddress,
      pickupLat: sessionIndex == 0 ? areaCoords.lat : order.pickupLat,
      pickupLng: sessionIndex == 0 ? areaCoords.lng : order.pickupLng,
      scheduledSessions: sessions,
      rescheduleCount: order.rescheduleCount + 1,
    );
    _orderUpdatedAt[order.id] = _nextTs();
    _notifyChanged(sync: true);
    return null;
  }

  /// Records a passed SIM Theory Exam and issues an official LPK E-Certificate.
  SimExamCertificate recordSimExamCertificate({
    required DrivingPackage simPackage,
    required String participantName,
    required String nik,
    required String phone,
    required String address,
    required int score,
    required int correctAnswers,
    required int totalQuestions,
    required String paymentMethod,
  }) {
    final now = DateTime.now();
    const months = [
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
    final dateLabel = '${now.day} ${months[now.month - 1]} ${now.year}';
    final codeSlug = simPackage.name.toUpperCase().replaceAll(' ', '-');
    final seq = (simCertificates.length + 1).toString().padLeft(4, '0');
    final cert = SimExamCertificate(
      id: 'SIMCERT-${now.millisecondsSinceEpoch}',
      certificateNumber: 'LPK-CIJ/${now.year}/$codeSlug/$seq',
      simPackageId: simPackage.id,
      simName: simPackage.name,
      participantName: participantName.trim(),
      nik: nik.trim(),
      phone: phone.trim(),
      address: address.trim(),
      score: score,
      correctAnswers: correctAnswers,
      totalQuestions: totalQuestions,
      pricePaid: simPackage.price,
      paymentMethod: paymentMethod,
      issuedDateLabel: dateLabel,
    );
    simCertificates.insert(0, cert);
    _simCertUpdatedAt[cert.id] = _nextTs();
    addAppNotification(
      customId: 'NTF-SISWA-SIM-${cert.id}',
      title: 'E-Sertifikat ${simPackage.name} Terbit!',
      message:
          'Nomor ${cert.certificateNumber} (Skor $score%) siap digunakan ke Satpas SIM.',
      severity: NotificationSeverity.success,
      category: 'Rapor',
      audiences: const ['siswa'],
    );
    addAppNotification(
      customId: 'NTF-ADMIN-SIM-${cert.id}',
      title: 'Peserta Lulus Ujian SIM: ${cert.participantName}',
      message:
          '${simPackage.name} • Skor $score% • Sertifikat ${cert.certificateNumber}.',
      severity: NotificationSeverity.success,
      category: 'Audit',
      audiences: const ['admin', 'master'],
    );
    _notifyChanged(sync: true);
    return cert;
  }

  void updateOrderStage(String orderId, TripStage newStage) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    final order = orders[idx];
    if (order.stage == TripStage.completed) return;

    var nextDriverLat = order.driverLat;
    var nextDriverLng = order.driverLng;
    var nextTrackingNote = order.trackingNote;
    switch (newStage) {
      case TripStage.accepted:
        nextTrackingNote = 'Mitra siap berangkat menuju titik jemput';
        break;
      case TripStage.onTheWay:
        nextDriverLat = double.parse(
          (order.driverLat + (order.pickupLat - order.driverLat) * 0.55)
              .toStringAsFixed(5),
        );
        nextDriverLng = double.parse(
          (order.driverLng + (order.pickupLng - order.driverLng) * 0.55)
              .toStringAsFixed(5),
        );
        nextTrackingNote = 'Mitra sedang OTW menuju titik jemput siswa';
        break;
      case TripStage.arrived:
        nextDriverLat = order.pickupLat;
        nextDriverLng = order.pickupLng;
        nextTrackingNote = 'Mitra sudah tiba di titik jemput';
        break;
      case TripStage.training:
        nextDriverLat = order.pickupLat;
        nextDriverLng = order.pickupLng;
        nextTrackingNote = 'Sesi latihan mengemudi sedang berlangsung';
        break;
      case TripStage.completed:
        nextDriverLat = order.pickupLat;
        nextDriverLng = order.pickupLng;
        nextTrackingNote = 'Sesi latihan selesai';
        break;
      case TripStage.rejected:
        nextTrackingNote = 'Order dialihkan ke mitra lain';
        break;
      case TripStage.pending:
        nextTrackingNote = 'Menunggu konfirmasi mitra';
        break;
    }

    orders[idx] = order.copyWith(
      stage: newStage,
      driverLat: nextDriverLat,
      driverLng: nextDriverLng,
      trackingNote: nextTrackingNote,
      payoutStatus: newStage == TripStage.completed
          ? PayoutReviewStatus.awaitingLpk
          : order.payoutStatus,
      lpkReviewNote: newStage == TripStage.completed
          ? 'Menunggu konfirmasi laporan hasil pelatihan dari Admin LPK'
          : order.lpkReviewNote,
    );
    _orderUpdatedAt[order.id] = _nextTs();

    switch (newStage) {
      case TripStage.accepted:
        addAppNotification(
          customId: 'NTF-SISWA-ACC-${order.id}',
          title: 'Order Diterima ${order.instructorName}!',
          message:
              '${order.packageName} siap dijalankan (${order.carInfo}). Tunggu instruktur bersiap berangkat.',
          severity: NotificationSeverity.success,
          category: 'Order',
          audiences: const ['siswa'],
        );
        break;
      case TripStage.onTheWay:
        addAppNotification(
          customId: 'NTF-SISWA-OTW-${order.id}',
          title: 'Mitra Sedang OTW Menjemput!',
          message:
              '${order.instructorName} sedang menuju ${order.pickupAddress}. Pantau live map & Street View di tab Jadwal.',
          severity: NotificationSeverity.info,
          category: 'Order',
          audiences: const ['siswa'],
        );
        break;
      case TripStage.arrived:
        addAppNotification(
          customId: 'NTF-SISWA-ARR-${order.id}',
          title: 'Instruktur Tiba di Titik Jemput!',
          message:
              '${order.instructorName} (${order.carInfo}) sudah sampai di lokasi Anda.',
          severity: NotificationSeverity.success,
          category: 'Order',
          audiences: const ['siswa'],
        );
        break;
      case TripStage.training:
        addAppNotification(
          customId: 'NTF-SISWA-TRN-${order.id}',
          title: 'Sesi Mengemudi Dimulai',
          message:
              'Pelatihan ${order.packageName} bersama ${order.instructorName} sedang berlangsung.',
          severity: NotificationSeverity.info,
          category: 'Order',
          audiences: const ['siswa'],
        );
        break;
      case TripStage.rejected:
        addAppNotification(
          customId: 'NTF-SISWA-REJ-${order.id}',
          title: 'Order Dialihkan ke Mitra Lain',
          message:
              'Instruktur ${order.instructorName} berhalangan. Sistem mencarikan instruktur terdekat lainnya.',
          severity: NotificationSeverity.warning,
          category: 'Order',
          audiences: const ['siswa'],
        );
        addAppNotification(
          customId: 'NTF-ADMIN-REJ-${order.id}',
          title: 'Order ${order.id} Ditolak Mitra',
          message:
              '${order.instructorName} menolak pesanan dari ${order.studentName}.',
          severity: NotificationSeverity.warning,
          category: 'Audit',
          audiences: const ['admin', 'master'],
        );
        break;
      case TripStage.completed:
      case TripStage.pending:
        break;
    }

    if (newStage == TripStage.completed) {
      mitraMonthlySessions += order.totalSessions;
      final instIdx = instructors.indexWhere((i) => i.id == order.instructorId);
      if (instIdx != -1) {
        final inst = instructors[instIdx];
        instructors[instIdx] = inst.copyWith(
          sessionsCompleted: inst.sessionsCompleted + order.totalSessions,
        );
        _instructorUpdatedAt[inst.id] = _nextTs();
      }
      addMitraNotification(
        customId: 'NTF-AWAIT-${order.id}',
        title: 'Sesi Selesai - Menunggu Verifikasi LPK',
        message:
            'Laporan pelatihan ${order.studentName} (${order.packageName}) dikirim ke Admin LPK. Dana Rp ${order.mitraEarning} akan cair setelah LPK mengonfirmasi hasil pelatihan beres.',
        severity: NotificationSeverity.info,
        category: 'Keuangan',
      );
      addAppNotification(
        customId: 'NTF-SISWA-DONE-${order.id}',
        title: 'Sesi Selesai! Beri Rating Instruktur',
        message:
            'Pelatihan ${order.packageName} selesai. Beri rating untuk ${order.instructorName} dan pantau nilai rapor Anda.',
        severity: NotificationSeverity.success,
        category: 'Penilaian',
        audiences: const ['siswa'],
      );
      addAppNotification(
        customId: 'NTF-ADMIN-DONE-${order.id}',
        title: 'Laporan Sesi Masuk: ${order.studentName}',
        message:
            'Pelatihan bersama ${order.instructorName} selesai. Verifikasi hasil di tab Audit/Mitra untuk pencairan Rp ${order.mitraEarning}.',
        severity: NotificationSeverity.info,
        category: 'Keuangan',
        audiences: const ['admin', 'master'],
      );
    }
    _notifyChanged(sync: true);
  }

  void _creditReleasedOrderIfNeeded(BookingOrder order) {
    if (order.payoutStatus != PayoutReviewStatus.released) return;
    if (_creditedOrderIds.contains(order.id)) return;
    _creditedOrderIds.add(order.id);
    mitraWalletBalance += order.mitraEarning;
    walletTransactions.insert(
      0,
      WalletTransaction(
        id: 'TRX-${order.id}',
        title: 'Dana Cair (Disetujui LPK) - ${order.studentName}',
        subtitle: 'Bagi hasil $mitraSplitPercent% (${order.packageName})',
        amount: order.mitraEarning,
        isCredit: true,
        dateLabel: 'Baru saja',
      ),
    );
    addMitraNotification(
      customId: 'NTF-REL-${order.id}',
      title: 'Dana Pelatihan Dicairkan Admin LPK!',
      message:
          'Laporan hasil pelatihan ${order.studentName} disetujui. +Rp ${order.mitraEarning} kini masuk ke Saldo Siap Cair.',
      severity: NotificationSeverity.success,
      category: 'Keuangan',
    );
  }

  /// Konfirmasi laporan hasil pelatihan oleh Admin LPK -> dana langsung dicairkan ke aplikasi Mitra.
  void confirmLpkPayout(String orderId, {String note = ''}) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    final order = orders[idx];
    final updated = order.copyWith(
      payoutStatus: PayoutReviewStatus.released,
      lpkReviewNote: note.trim().isNotEmpty
          ? note.trim()
          : 'Laporan pelatihan & penilaian siswa terverifikasi aman oleh Admin LPK',
      sanctionTitle: '',
    );
    orders[idx] = updated;
    _orderUpdatedAt[order.id] = _nextTs();
    _creditReleasedOrderIfNeeded(updated);

    final instIdx = instructors.indexWhere((i) => i.id == order.instructorId);
    if (instIdx != -1 && instructors[instIdx].isSanctioned) {
      instructors[instIdx] = instructors[instIdx].copyWith(
        isSanctioned: false,
        sanctionNote: '',
      );
      _instructorUpdatedAt[instructors[instIdx].id] = _nextTs();
    }
    addAppNotification(
      customId: 'NTF-SISWA-FIN-${order.id}',
      title: 'Administrasi Pelatihan Selesai',
      message:
          'Admin LPK telah memverifikasi penyelesaian kursus ${order.packageName} Anda bersama ${order.instructorName}.',
      severity: NotificationSeverity.info,
      category: 'Order',
      audiences: const ['siswa'],
    );
    _notifyChanged(sync: true);
  }

  /// Penahanan dana (pending) dan pemberian sanksi jika ditemukan rating/etika buruk atau pelecehan.
  void sanctionLpkOrder({
    required String orderId,
    required String sanctionReason,
    required String sanctionAction,
    bool suspendInstructor = true,
  }) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    final order = orders[idx];
    orders[idx] = order.copyWith(
      payoutStatus: PayoutReviewStatus.heldSanction,
      lpkReviewNote: sanctionReason.trim(),
      sanctionTitle: sanctionAction.trim(),
    );
    _orderUpdatedAt[order.id] = _nextTs();

    final instIdx = instructors.indexWhere((i) => i.id == order.instructorId);
    if (instIdx != -1) {
      final inst = instructors[instIdx];
      instructors[instIdx] = inst.copyWith(
        isSanctioned: true,
        sanctionNote: sanctionAction.trim(),
        isOnline: suspendInstructor ? false : inst.isOnline,
      );
      _instructorUpdatedAt[inst.id] = _nextTs();
    }
    if (suspendInstructor &&
        userName.isNotEmpty &&
        order.instructorName.toLowerCase() == userName.toLowerCase()) {
      mitraIsOnline = false;
    }

    addMitraNotification(
      customId: 'NTF-SANC-${order.id}',
      title: 'Pencairan Ditahan & Sanksi Diterbitkan',
      message: '$sanctionAction — $sanctionReason',
      severity: NotificationSeverity.danger,
      category: 'Sanksi',
    );
    addAppNotification(
      customId: 'NTF-SISWA-SANCFIN-${order.id}',
      title: 'Sanksi Resmi LPK Diterbitkan',
      message:
          'Tindak lanjut laporan terhadap ${order.instructorName}: $sanctionAction.',
      severity: NotificationSeverity.warning,
      category: 'Keamanan',
      audiences: const ['siswa'],
    );
    _notifyChanged(sync: true);
  }

  void updateOrderDriverLocation({
    required String orderId,
    required double lat,
    required double lng,
    String? trackingNote,
  }) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    final order = orders[idx];
    orders[idx] = order.copyWith(
      driverLat: double.parse(lat.toStringAsFixed(5)),
      driverLng: double.parse(lng.toStringAsFixed(5)),
      trackingNote: trackingNote ?? 'Lokasi live mitra diperbarui',
    );
    _orderUpdatedAt[order.id] = _nextTs();
    _notifyChanged(sync: true);
  }

  void submitEvaluation({
    required String moduleId,
    required int score,
    required String notes,
    String material = '',
  }) {
    final idx = modules.indexWhere((m) => m.id == moduleId);
    if (idx != -1) {
      final cleanNotes = notes.trim();
      final cleanMaterial = material.trim();
      modules[idx] = modules[idx].copyWith(
        subtitle: cleanMaterial.isNotEmpty
            ? cleanMaterial
            : modules[idx].subtitle,
        completed: true,
        score: score,
        instructorNotes: cleanNotes.isEmpty ? null : cleanNotes,
      );
      _moduleUpdatedAt[moduleId] = _nextTs();
      final modTitle = modules[idx].title;
      addAppNotification(
        customId: 'NTF-SISWA-EVAL-$moduleId-$score',
        title: 'Nilai Rapor Diperbarui ($score/100)',
        message:
            '$modTitle selesai dinilai instruktur${cleanNotes.isNotEmpty ? ': $cleanNotes' : '.'}',
        severity: NotificationSeverity.success,
        category: 'Rapor',
        audiences: const ['siswa'],
      );
      addAppNotification(
        customId: 'NTF-ADMIN-EVAL-$moduleId-$score',
        title: 'Evaluasi $modTitle Diisi Mitra',
        message: 'Skor $score/100 tercatat untuk pembaruan rapor siswa.',
        severity: NotificationSeverity.info,
        category: 'Audit',
        audiences: const ['admin', 'master'],
      );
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
      driverBackground: 'Instruktur LPK',
      simType: simType,
      carInfo: carInfo,
      area: area,
      status: 'pending',
    );
    pendingMitras.insert(0, pm);
    _pendingMitraUpdatedAt[pm.id] = _nextTs();
    addAppNotification(
      customId: 'NTF-ADMIN-KYC-${pm.id}',
      title: 'Pengajuan Mitra Baru: $name',
      message: '$carInfo ($simType • $area) menunggu verifikasi KYC Admin LPK.',
      severity: NotificationSeverity.info,
      category: 'Audit',
      audiences: const ['admin', 'master'],
    );
    addMitraNotification(
      customId: 'NTF-MITRA-KYC-${pm.id}',
      title: 'Pengajuan Verifikasi Mitra Terkirim',
      message: 'Dokumen KYC & unit $carInfo sedang ditinjau Admin LPK.',
      severity: NotificationSeverity.info,
      category: 'Sistem',
    );
    _notifyChanged(sync: true);
  }

  void approveMitra(String id) {
    final idx = pendingMitras.indexWhere((m) => m.id == id);
    if (idx == -1) return;
    final m = pendingMitras[idx];
    final assignedCode = m.instructorCode.isNotEmpty
        ? m.instructorCode
        : 'INS-${(101 + instructors.length)}';
    pendingMitras[idx] = m.copyWith(
      status: 'approved',
      instructorCode: assignedCode,
      safetyTrainingPassed: true,
    );
    _pendingMitraUpdatedAt[m.id] = _nextTs();

    if (userName.isNotEmpty && m.name.toLowerCase() == userName.toLowerCase()) {
      mitraInstructorCode = assignedCode;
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
        name: m.name,
        initial: m.name
            .trim()
            .split(' ')
            .take(2)
            .map((w) => w[0].toUpperCase())
            .join(),
        originDriver: 'Instruktur Terverifikasi LPK',
        carModel: carModel,
        plateNumber: plateNumber,
        rating: 0.0,
        reviews: 0,
        distanceKm: 3.1,
        etaMinutes: 10,
        transmissions: const ['Manual', 'Matic'],
        experienceYears: 2,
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
    addMitraNotification(
      customId: 'NTF-MITRA-APP-${m.id}',
      title: 'Akun Mitra Disetujui LPK ($assignedCode)!',
      message:
          'Selamat! Anda resmi aktif di radar siswa dengan unit ${m.carInfo}.',
      severity: NotificationSeverity.success,
      category: 'Sistem',
    );
    addAppNotification(
      customId: 'NTF-SISWA-APP-${m.id}',
      title: 'Instruktur Baru Terverifikasi: ${m.name}',
      message:
          'Instruktur area ${m.area} (${m.carInfo}) kini tersedia untuk dipesan.',
      severity: NotificationSeverity.info,
      category: 'Order',
      audiences: const ['siswa'],
    );
    _notifyChanged(sync: true);
  }

  /// Memberikan penilaian bintang (1-5) serta sikap/keamanan pelatih dari siswa.
  /// Rating buruk (<= 2 bintang) atau indikasi perilaku kasar/mesum/pelecehan seksual
  /// otomatis menahan pencairan dana (pending) dan memicu sanksi dari LPK.
  void rateInstructor({
    required String orderId,
    required int stars,
    String conductLabel = 'Baik & Profesional',
    String comment = '',
  }) {
    final clampedStars = stars.clamp(1, 5);
    final oIdx = orders.indexWhere((o) => o.id == orderId);
    if (oIdx == -1) return;
    final order = orders[oIdx];
    if (order.stage != TripStage.completed || order.studentRating != null) {
      return;
    }

    final isSevereSexual =
        conductLabel.toLowerCase().contains('mesum') ||
        conductLabel.toLowerCase().contains('pelecehan');
    final isBadRatingOrConduct =
        clampedStars <= 2 ||
        conductLabel == 'Sikap Buruk / Kasar' ||
        isSevereSexual;

    final cleanComment = comment.trim();
    final nextPayoutStatus =
        isBadRatingOrConduct &&
            order.payoutStatus != PayoutReviewStatus.released
        ? PayoutReviewStatus.heldSanction
        : order.payoutStatus;
    final nextSanctionTitle = isBadRatingOrConduct
        ? (isSevereSexual
              ? 'Dana Ditahan • Skorsing Berat & Audit Pelecehan Seksual'
              : 'Dana Ditahan (Pending) • Teguran Resmi & Evaluasi Etika LPK')
        : order.sanctionTitle;
    final nextReviewNote = isBadRatingOrConduct
        ? 'Rating siswa $clampedStars★ ($conductLabel)${cleanComment.isNotEmpty ? ': $cleanComment' : ''}'
        : 'Rating siswa $clampedStars★ ($conductLabel) — Menunggu verifikasi Admin LPK';

    orders[oIdx] = order.copyWith(
      studentRating: clampedStars,
      studentConductLabel: conductLabel,
      payoutStatus: nextPayoutStatus,
      sanctionTitle: nextSanctionTitle,
      lpkReviewNote: nextReviewNote,
    );
    _orderUpdatedAt[order.id] = _nextTs();

    final iIdx = instructors.indexWhere((i) => i.id == order.instructorId);
    if (iIdx != -1) {
      final inst = instructors[iIdx];
      final nextReviews = inst.reviews + 1;
      final nextRating = double.parse(
        (((inst.rating * inst.reviews) + clampedStars) / nextReviews)
            .toStringAsFixed(1),
      );
      instructors[iIdx] = inst.copyWith(
        rating: nextRating,
        reviews: nextReviews,
        isSanctioned: isBadRatingOrConduct ? true : inst.isSanctioned,
        sanctionNote: isBadRatingOrConduct
            ? nextSanctionTitle
            : inst.sanctionNote,
        isOnline: isSevereSexual ? false : inst.isOnline,
      );
      _instructorUpdatedAt[inst.id] = _nextTs();
    }

    if (isBadRatingOrConduct) {
      complaints.insert(
        0,
        ComplaintReport(
          id: 'CMP-${101 + complaints.length}',
          reporterName: order.studentName,
          targetName: order.instructorName,
          category: isSevereSexual
              ? 'Pelecehan Seksual / Mesum'
              : 'Sikap Buruk / Rating Rendah',
          message:
              '[$clampedStars★ • $conductLabel] ${cleanComment.isNotEmpty ? cleanComment : 'Dilaporkan siswa melalui form rating sesi ${order.id}.'}',
          dateLabel: 'Baru saja',
          status: 'open',
        ),
      );
      _complaintUpdatedAt[complaints.first.id] = _nextTs();
      addMitraNotification(
        customId: 'NTF-RATE-BAD-${order.id}',
        title: isSevereSexual
            ? 'Sanksi Berat: Laporan Pelecehan Siswa'
            : 'Dana Pending: Rating Buruk Siswa',
        message: nextSanctionTitle,
        severity: NotificationSeverity.danger,
        category: 'Sanksi',
      );
      addAppNotification(
        customId: 'NTF-ADMIN-SANC-${order.id}',
        title: isSevereSexual
            ? 'DARURAT: Laporan Pelecehan (${order.instructorName})'
            : 'Peringatan Rating Buruk (${order.instructorName})',
        message:
            'Dana order ${order.id} otomatis ditahan. Segera audit di tab Audit/Mitra.',
        severity: NotificationSeverity.danger,
        category: 'Sanksi',
        audiences: const ['admin', 'master'],
      );
      addAppNotification(
        customId: 'NTF-SISWA-SANC-${order.id}',
        title: 'Laporan Keamanan Diterima LPK',
        message:
            'Terima kasih. Dana ${order.instructorName} otomatis ditahan dan akun diaudit tim LPK.',
        severity: NotificationSeverity.warning,
        category: 'Keamanan',
        audiences: const ['siswa'],
      );
    } else {
      addMitraNotification(
        customId: 'NTF-RATE-OK-${order.id}',
        title: 'Rating $clampedStars★ Diterima dari ${order.studentName}',
        message:
            'Siswa menilai sikap: $conductLabel. Menunggu pencairan final Admin LPK.',
        severity: NotificationSeverity.success,
        category: 'Penilaian',
      );
      addAppNotification(
        customId: 'NTF-ADMIN-RATE-${order.id}',
        title: 'Rating $clampedStars★ untuk ${order.instructorName}',
        message:
            'Penilaian dari ${order.studentName}: $conductLabel. Siap konfirmasi pencairan dana.',
        severity: NotificationSeverity.success,
        category: 'Penilaian',
        audiences: const ['admin', 'master'],
      );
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
    if (!isMaster) return;
    final platform = 100 - mitra - lpk;
    if (platform < 5) return;
    mitraSplitPercent = mitra;
    lpkSplitPercent = lpk;
    platformSplitPercent = platform;
    _splitUpdatedAt = _nextTs();
    _notifyChanged(sync: true);
  }

  void toggleServiceArea(int index) {
    serviceAreas[index] = serviceAreas[index].copyWith(
      active: !serviceAreas[index].active,
    );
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
          .where(
            (m) =>
                m.completed || m.score != null || m.subtitle.trim().isNotEmpty,
          )
          .map(
            (m) => {
              'id': m.id,
              'subtitle': m.subtitle,
              'completed': m.completed,
              'score': m.score,
              'instructorNotes': m.instructorNotes,
              'updatedAt': _moduleUpdatedAt[m.id] ?? 1,
            },
          )
          .toList(),
      'corporateRequests': corporateRequests
          .map(
            (c) => {
              'id': c.id,
              'companyName': c.companyName,
              'contactPhone': c.contactPhone,
              'driverCount': c.driverCount,
              'programName': c.programName,
              'dateLabel': c.dateLabel,
              'status': c.status,
              'updatedAt': _corporateUpdatedAt[c.id] ?? 1,
            },
          )
          .toList(),
      'complaints': complaints
          .map(
            (c) => {
              'id': c.id,
              'reporterName': c.reporterName,
              'targetName': c.targetName,
              'category': c.category,
              'message': c.message,
              'dateLabel': c.dateLabel,
              'status': c.status,
              'updatedAt': _complaintUpdatedAt[c.id] ?? 1,
            },
          )
          .toList(),
      'simCertificates': simCertificates
          .map((c) => c.toJson(_simCertUpdatedAt[c.id] ?? 1))
          .toList(),
      'notifications': notifications
          .where((n) => _notificationUpdatedAt.containsKey(n.id))
          .map((n) => n.toJson(_notificationUpdatedAt[n.id] ?? 1))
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
          _lastTs = max(_lastTs, ts);
          if (currentRole == UserRole.mitra &&
              userName.isNotEmpty &&
              remote.name.toLowerCase() == userName.toLowerCase()) {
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
        final shouldTake =
            idx == -1 ||
            ts > localTs ||
            (remote.status == 'approved' &&
                pendingMitras[idx].status != 'approved');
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
        final shouldTake =
            idx == -1 ||
            ts > localTs ||
            (remote.stage.index > orders[idx].stage.index &&
                orders[idx].stage != TripStage.rejected);
        if (shouldTake) {
          if (idx == -1) {
            orders.insert(0, remote);
            if (remote.stage == TripStage.pending) {
              addMitraNotification(
                customId: 'NTF-ORD-${remote.id}',
                title: 'Order Baru dari ${remote.studentName}',
                message:
                    '${remote.packageName} • ${remote.pickupAddress} (+Rp ${remote.mitraEarning})',
                severity: NotificationSeverity.info,
                category: 'Order',
              );
            }
          } else {
            orders[idx] = remote;
          }
          if (remote.payoutStatus == PayoutReviewStatus.released) {
            _creditReleasedOrderIfNeeded(remote);
          } else if (remote.payoutStatus == PayoutReviewStatus.heldSanction) {
            addMitraNotification(
              customId: 'NTF-SANC-${remote.id}',
              title: 'Dana Ditahan & Sanksi Aktif',
              message:
                  '${remote.sanctionTitle.isNotEmpty ? remote.sanctionTitle : 'Dana pending review'} — ${remote.lpkReviewNote}',
              severity: NotificationSeverity.danger,
              category: 'Sanksi',
            );
          }
          _orderUpdatedAt[id] = max(ts, localTs);
          _lastTs = max(_lastTs, ts);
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
        final remoteCompleted = map['completed'] as bool? ?? false;
        final remoteScore = (map['score'] as num?)?.toInt();
        final idx = modules.indexWhere((m) => m.id == id);
        if (idx != -1) {
          final local = modules[idx];
          final remoteSubtitle = map['subtitle']?.toString();
          final firstGradeWins =
              (remoteCompleted || remoteScore != null) &&
              !local.completed &&
              local.score == null;
          if (ts > (_moduleUpdatedAt[id] ?? 0) || firstGradeWins) {
            modules[idx] = local.copyWith(
              subtitle:
                  (remoteSubtitle != null && remoteSubtitle.trim().isNotEmpty)
                  ? remoteSubtitle.trim()
                  : local.subtitle,
              completed: remoteCompleted,
              score: remoteScore,
              instructorNotes: map['instructorNotes']?.toString(),
            );
            _moduleUpdatedAt[id] = max(ts, _moduleUpdatedAt[id] ?? 0);
            _lastTs = max(_lastTs, ts);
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

    final rawSimCerts = data['simCertificates'];
    if (rawSimCerts is List) {
      for (final item in rawSimCerts) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final id = map['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        final ts = (map['updatedAt'] as num?)?.toInt() ?? 1;
        if (ts > (_simCertUpdatedAt[id] ?? 0)) {
          final cert = SimExamCertificate.fromJson(map);
          final idx = simCertificates.indexWhere((c) => c.id == id);
          if (idx == -1) {
            simCertificates.insert(0, cert);
          } else {
            simCertificates[idx] = cert;
          }
          _simCertUpdatedAt[id] = ts;
          _lastTs = max(_lastTs, ts);
          changed = true;
        }
      }
    }

    final rawSplit = data['splitConfig'];
    if (rawSplit is Map) {
      final ts = (rawSplit['updatedAt'] as num?)?.toInt() ?? 0;
      if (ts > _splitUpdatedAt) {
        mitraSplitPercent =
            (rawSplit['mitra'] as num?)?.toInt() ?? mitraSplitPercent;
        lpkSplitPercent = (rawSplit['lpk'] as num?)?.toInt() ?? lpkSplitPercent;
        platformSplitPercent =
            (rawSplit['platform'] as num?)?.toInt() ?? platformSplitPercent;
        _splitUpdatedAt = ts;
        changed = true;
      }
    }

    final rawNotifications = data['notifications'];
    if (rawNotifications is List) {
      for (final item in rawNotifications) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final id = map['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        final ts = (map['updatedAt'] as num?)?.toInt() ?? 1;
        if (ts > (_notificationUpdatedAt[id] ?? 0) &&
            !notifications.any((n) => n.id == id)) {
          notifications.insert(0, MitraNotification.fromJson(map));
          _notificationUpdatedAt[id] = ts;
          _lastTs = max(_lastTs, ts);
          changed = true;
        }
      }
    }

    if (changed) {
      notifyListeners();
    }
  }

  static int max(int a, int b) => a >= b ? a : b;

  int get totalBranchOmzet =>
      orders
          .where((o) => o.stage != TripStage.rejected)
          .fold<int>(0, (sum, o) => sum + o.totalPrice) +
      simCertificates.fold<int>(0, (sum, c) => sum + c.pricePaid);

  int get activeStudentCount => orders.map((o) => o.studentName).toSet().length;

  int get totalNationalOmzet =>
      totalBranchOmzet +
      lpkBranches
          .where((b) => b.status == 'verified')
          .fold<int>(0, (sum, b) => sum + b.monthlyOmzet);

  int get totalNationalDrivers =>
      instructors.length +
      lpkBranches
          .where((b) => b.status == 'verified')
          .fold<int>(0, (sum, b) => sum + b.activeDrivers);

  int get totalNationalStudents =>
      activeStudentCount +
      lpkBranches
          .where((b) => b.status == 'verified')
          .fold<int>(0, (sum, b) => sum + b.activeStudents);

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

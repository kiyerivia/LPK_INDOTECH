import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lpk_indotech/apps/console_app.dart';
import 'package:lpk_indotech/apps/mitra_app.dart';
import 'package:lpk_indotech/apps/user_app.dart';
import 'package:lpk_indotech/models/app_models.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Dedicated test accounts login cleanly on CIJ Driving, CIJ Mitra, and CIJ Master without demo shortcuts', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const UserApp());
    await tester.pumpAndSettle();
    expect(find.text('Gunakan akun demo untuk login'), findsNothing);
    final userFields = find.byType(TextField);
    await tester.enterText(userFields.at(0), 'siswa@lpk-cij.id');
    await tester.enterText(userFields.at(1), 'Siswa@2026');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Halo, Dimas'), findsOneWidget);
    expect(find.text('Layanan'), findsNothing);
    expect(find.text('Pilihan Paket'), findsOneWidget);
    expect(find.text('Paket Pelatihan SIM'), findsOneWidget);
    expect(find.text('Sertifikat LPK'), findsNothing);
    expect(find.text('Pelatihan Tim'), findsNothing);

    await tester.pumpWidget(const MitraApp());
    await tester.pumpAndSettle();
    expect(find.text('Gunakan akun demo untuk login'), findsNothing);
    final mitraFields = find.byType(TextField);
    await tester.enterText(mitraFields.at(0), 'mitra@lpk-cij.id');
    await tester.enterText(mitraFields.at(1), 'Mitra@2026');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Bambang Sugiantoro'), findsWidgets);
    expect(find.text('Radar Siaran Mitra'), findsOneWidget);

    await tester.pumpWidget(const ConsoleApp());
    await tester.pumpAndSettle();
    expect(find.text('Gunakan akun demo untuk login'), findsNothing);
    final consoleFields = find.byType(TextField);
    await tester.enterText(consoleFields.at(0), 'superadmin@lpk-cij.id');
    await tester.enterText(consoleFields.at(1), 'SuperAdmin@CIJ2026');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('LPK Admin'), findsOneWidget);
    expect(find.text('LPK Citra Indotech Jaya'), findsWidgets);
  });

  testWidgets(
    'Full Simulation: Register Driver -> Approve ID -> Register Siswa -> Book Regular Rp650k -> Escrow Lock -> Finish Course -> Bank Withdrawal Rp468k -> Student Rating & Complaint',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final sharedState = AppState();

      // =========================================================================
      // STEP 1: Mitra Driver mendaftar akun baru di CIJ Mitra (WA OTP + Email OTP)
      // =========================================================================
      await tester.pumpWidget(MitraApp(sharedState: sharedState));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Daftar Akun Mitra'));
      await tester.pumpAndSettle();

      final mitraFields = find.byType(TextField);
      await tester.enterText(mitraFields.at(0), 'Andi Pratama');
      await tester.enterText(mitraFields.at(1), '081234567801');
      await tester.tap(find.text('Kirim OTP').first);
      await tester.pumpAndSettle();

      final driverWaText = tester.widget<Text>(find.textContaining('Kode OTP uji coba:')).data!;
      final driverWaOtp = RegExp(r'\d{6}').firstMatch(driverWaText)!.group(0)!;
      await tester.enterText(find.widgetWithText(TextField, '6 digit kode'), driverWaOtp);
      await tester.tap(find.text('Verifikasi'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'nama@email.com'), 'andi.driver@cij.id');
      await tester.tap(find.text('Kirim OTP'));
      await tester.pumpAndSettle();

      final driverEmailText = tester.widget<Text>(find.textContaining('Kode OTP uji coba:')).data!;
      final driverEmailOtp = RegExp(r'\d{6}').firstMatch(driverEmailText)!.group(0)!;
      await tester.enterText(find.widgetWithText(TextField, '6 digit kode'), driverEmailOtp);
      await tester.tap(find.text('Verifikasi'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Toyota Avanza - R 1842 BS'), 'Honda Brio - R 4512 CD');
      await tester.enterText(find.widgetWithText(TextField, 'SIM A Aktif'), 'SIM A Aktif');
      await tester.enterText(find.widgetWithText(TextField, 'Minimal 6 karakter'), 'Driver@2026');
      await tester.ensureVisible(find.text('Daftar Mitra'));
      await tester.tap(find.text('Daftar Mitra'));
      await tester.pumpAndSettle();

      expect(sharedState.pendingMitras.length, 1);
      expect(sharedState.pendingMitras.first.name, 'Andi Pratama');

      // =========================================================================
      // STEP 2: Admin / Master menyetujui KYC & menerbitkan ID INS-101
      // =========================================================================
      await tester.pumpWidget(ConsoleApp(sharedState: sharedState));
      await tester.pumpAndSettle();

      final consoleLoginFields = find.byType(TextField);
      await tester.enterText(consoleLoginFields.at(0), 'master@indotech.id');
      await tester.enterText(consoleLoginFields.at(1), 'Indotech@2026');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Audit'));
      await tester.pumpAndSettle();
      expect(find.text('Andi Pratama'), findsWidgets);

      await tester.ensureVisible(find.text('Setujui & Aktifkan ke Radar Siswa'));
      await tester.tap(find.text('Setujui & Aktifkan ke Radar Siswa'));
      await tester.pumpAndSettle();

      expect(sharedState.instructors.length, 1);
      expect(sharedState.instructors.first.name, 'Andi Pratama');
      expect(sharedState.instructors.first.instructorCode, 'INS-101');
      expect(sharedState.instructors.first.reviews, 0);

      sharedState.logout();

      // =========================================================================
      // STEP 3: Siswa mendaftar, memesan paket Regular Manual (Rp 650.000 -> Mitra 72% = Rp 468.000)
      // =========================================================================
      await tester.pumpWidget(UserApp(sharedState: sharedState));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Daftar Akun Driving'));
      await tester.pumpAndSettle();

      final siswaRegFields = find.byType(TextField);
      await tester.enterText(siswaRegFields.at(0), 'Siti Rahma');
      await tester.enterText(siswaRegFields.at(1), '081345678902');
      await tester.tap(find.text('Kirim OTP').first);
      await tester.pumpAndSettle();

      final siswaWaText = tester.widget<Text>(find.textContaining('Kode OTP uji coba:')).data!;
      final siswaWaOtp = RegExp(r'\d{6}').firstMatch(siswaWaText)!.group(0)!;
      await tester.enterText(find.widgetWithText(TextField, '6 digit kode'), siswaWaOtp);
      await tester.tap(find.text('Verifikasi'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'nama@email.com'), 'siti.rahma@cij.id');
      await tester.tap(find.text('Kirim OTP'));
      await tester.pumpAndSettle();

      final siswaEmailText = tester.widget<Text>(find.textContaining('Kode OTP uji coba:')).data!;
      final siswaEmailOtp = RegExp(r'\d{6}').firstMatch(siswaEmailText)!.group(0)!;
      await tester.enterText(find.widgetWithText(TextField, '6 digit kode'), siswaEmailOtp);
      await tester.tap(find.text('Verifikasi'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Minimal 6 karakter'), 'Siswa@2026');
      await tester.ensureVisible(find.text('Daftar'));
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();

      final siswaLoginFields = find.byType(TextField);
      await tester.enterText(siswaLoginFields.at(0), 'siti.rahma@cij.id');
      await tester.enterText(siswaLoginFields.at(1), 'Siswa@2026');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Halo, Siti'), findsOneWidget);
      expect(find.text('Andi Pratama'), findsWidgets);

      // Simulasikan pengajuan pelatihan driver perusahaan masuk ke Admin LPK
      sharedState.submitCorporateTraining(
        companyName: 'PT Logistik Banyumas',
        contactPhone: '081345678902',
        driverCount: 20,
        programName: 'Safety Driving',
        dateLabel: 'Sesuai jadwal LPK',
      );
      expect(sharedState.corporateRequests.length, 1);
      expect(sharedState.corporateRequests.first.driverCount, 20);

      // Buka tab Cari (Radar) dan booking Andi Pratama (default Populer = Regular Manual 6x Rp 650.000)
      await tester.tap(find.text('Cari'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Andi Pratama'), findsWidgets);

      await tester.ensureVisible(find.textContaining('Pilih & Booking'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.textContaining('Pilih & Booking'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.ensureVisible(find.text('Pilih Jadwal'));
      await tester.tap(find.text('Pilih Jadwal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.ensureVisible(find.text('Review & Bayar'));
      await tester.tap(find.text('Review & Bayar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Pastikan rincian Rp 650.000 -> Rp 468.000 / Rp 104.000 / Rp 78.000 tampil
      expect(find.text('Rp 650.000'), findsOneWidget);
      expect(find.text('Rp 468.000'), findsOneWidget);
      expect(find.text('Rp 104.000'), findsOneWidget);
      expect(find.text('Rp 78.000'), findsOneWidget);

      await tester.ensureVisible(find.text('Bayar & Order Mitra'));
      await tester.tap(find.text('Bayar & Order Mitra'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Order Terkirim'), findsOneWidget);
      await tester.tap(find.text('Lihat di Jadwal Saya'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(sharedState.orders.length, 1);
      expect(sharedState.orders.first.studentName, 'Siti Rahma');
      expect(sharedState.orders.first.instructorName, 'Andi Pratama');
      expect(sharedState.orders.first.totalPrice, 650000);
      expect(sharedState.orders.first.mitraEarning, 468000);

      sharedState.logout();

      // =========================================================================
      // STEP 4: Driver login di CIJ Mitra, verifikasi dana Rp 468.000 DITAHAN sebelum selesai
      // =========================================================================
      await tester.pumpWidget(MitraApp(sharedState: sharedState));
      await tester.pumpAndSettle();

      final driverLoginFields = find.byType(TextField);
      await tester.enterText(driverLoginFields.at(0), 'andi.driver@cij.id');
      await tester.enterText(driverLoginFields.at(1), 'Driver@2026');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Andi Pratama'), findsWidgets);

      await tester.tap(find.text('Dompet'));
      await tester.pumpAndSettle();

      expect(sharedState.mitraWalletBalance, 0);
      expect(sharedState.mitraEscrowBalance, 468000);
      expect(sharedState.canWithdrawMitraWallet, isFalse);
      expect(sharedState.withdrawWallet(468000, 'Bank BCA ****4821'), isFalse);
      expect(find.text('Dana Ditahan (Kursus Berjalan)'), findsOneWidget);
      expect(find.text('Selesaikan Kursus untuk Cairkan'), findsOneWidget);

      // =========================================================================
      // STEP 5: Driver aktifkan Online, terima order, jalankan kursus sampai SELESAI
      // =========================================================================
      await tester.tap(find.text('Order'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text('Online - Siap Terima Order'), findsOneWidget);
      expect(find.text('Siti Rahma'), findsOneWidget);

      await tester.ensureVisible(find.text('Terima Order'));
      await tester.tap(find.text('Terima Order'));
      await tester.pumpAndSettle();
      expect(sharedState.orders.first.stage, TripStage.accepted);
      expect(sharedState.mitraWalletBalance, 0);
      expect(sharedState.mitraEscrowBalance, 468000);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Berangkat ke Lokasi Siswa'));
      await tester.tap(find.text('Berangkat ke Lokasi Siswa'));
      await tester.pumpAndSettle();
      expect(sharedState.orders.first.stage, TripStage.onTheWay);
      expect(sharedState.mitraWalletBalance, 0);

      await tester.ensureVisible(find.text('Saya Sudah Tiba di Lokasi'));
      await tester.tap(find.text('Saya Sudah Tiba di Lokasi'));
      await tester.pumpAndSettle();
      expect(sharedState.orders.first.stage, TripStage.arrived);
      expect(sharedState.mitraWalletBalance, 0);

      await tester.ensureVisible(find.text('Mulai Sesi Pelatihan (2 Jam)'));
      await tester.tap(find.text('Mulai Sesi Pelatihan (2 Jam)'));
      await tester.pumpAndSettle();
      expect(sharedState.orders.first.stage, TripStage.training);
      expect(sharedState.mitraWalletBalance, 0);
      expect(sharedState.canWithdrawMitraWallet, isFalse);

      await tester.ensureVisible(find.text('Selesai Latihan & Isi Nilai'));
      await tester.tap(find.text('Selesai Latihan & Isi Nilai'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      expect(sharedState.orders.first.stage, TripStage.completed);
      expect(sharedState.mitraEscrowBalance, 0);
      expect(sharedState.mitraWalletBalance, 468000);
      expect(sharedState.canWithdrawMitraWallet, isTrue);

      // =========================================================================
      // STEP 6: Setelah kursus kelar, driver cairkan Rp 468.000 ke rekening bank!
      // =========================================================================
      await tester.tap(find.text('Dompet'));
      await tester.pumpAndSettle();

      expect(find.text('Rp 468.000'), findsOneWidget);
      expect(find.text('Cairkan ke Rekening Bank'), findsOneWidget);

      await tester.tap(find.text('Cairkan ke Rekening Bank'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bank BCA ****4821'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cairkan Rp 468.000'));
      await tester.pumpAndSettle();

      expect(sharedState.mitraWalletBalance, 0);
      expect(sharedState.walletTransactions.first.title, 'Pencairan ke Bank BCA ****4821');
      expect(sharedState.walletTransactions.first.amount, 468000);
      expect(sharedState.walletTransactions.first.isCredit, isFalse);
      expect(find.text('Pencairan ke Bank BCA ****4821'), findsOneWidget);
    },
  );

  testWidgets(
    'Cross-App Snapshot Sync: Isolated Demo Mitra goes Online -> Isolated Demo Siswa detects, books Regular, Mitra finishes & withdraws',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      // Tiga state terpisah mensimulasikan 3 subdomain Vercel yang berbeda
      final mitraState = AppState(enableSync: false);
      final siswaState = AppState(enableSync: false);
      final masterState = AppState(enableSync: false);

      void syncAll(AppState source) {
        final snap = source.toSharedSnapshot();
        for (final peer in [mitraState, siswaState, masterState]) {
          if (!identical(peer, source)) {
            peer.mergeSharedSnapshot(snap);
          }
        }
      }

      // 1. Mitra login memakai akun mitra resmi di CIJ Mitra & aktifkan Online
      await tester.pumpWidget(MitraApp(sharedState: mitraState));
      await tester.pumpAndSettle();
      final mitraLoginFields = find.byType(TextField);
      await tester.enterText(mitraLoginFields.at(0), 'mitra@lpk-cij.id');
      await tester.enterText(mitraLoginFields.at(1), 'Mitra@2026');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Bambang Sugiantoro'), findsWidgets);
      expect(find.text('Radar Nonaktif'), findsOneWidget);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text('Online - Siap Terima Order'), findsOneWidget);
      expect(find.text('Aktif di Radar Siswa'), findsOneWidget);

      // Sinkronkan snapshot Mitra ke Siswa dan Master
      syncAll(mitraState);

      // 2. Siswa login memakai akun siswa resmi di CIJ Driving -> harus mendeteksi Bambang Sugiantoro di Radar!
      await tester.pumpWidget(UserApp(sharedState: siswaState));
      await tester.pumpAndSettle();
      final siswaLoginFields = find.byType(TextField);
      await tester.enterText(siswaLoginFields.at(0), 'siswa@lpk-cij.id');
      await tester.enterText(siswaLoginFields.at(1), 'Siswa@2026');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Halo, Dimas'), findsOneWidget);
      expect(find.text('Bambang Sugiantoro'), findsOneWidget);

      // Siswa buka Radar -> Bambang Sugiantoro muncul dan langsung dipesan
      await tester.tap(find.text('Cari'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Bambang Sugiantoro'), findsWidgets);

      await tester.ensureVisible(find.textContaining('Pilih & Booking'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.textContaining('Pilih & Booking'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.ensureVisible(find.text('Pilih Jadwal'));
      await tester.tap(find.text('Pilih Jadwal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.ensureVisible(find.text('Review & Bayar'));
      await tester.tap(find.text('Review & Bayar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.ensureVisible(find.text('Bayar & Order Mitra'));
      await tester.tap(find.text('Bayar & Order Mitra'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Lihat di Jadwal Saya'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Sinkronkan order dari CIJ Driving ke CIJ Mitra dan CIJ Master
      syncAll(siswaState);

      expect(mitraState.orders.length, 1);
      expect(masterState.totalBranchOmzet, 650000);
      expect(mitraState.mitraEscrowBalance, 468000);
      expect(mitraState.mitraWalletBalance, 0);

      // 3. Mitra menerima, menyelesaikan kursus, lalu mencairkan Rp 468.000
      await tester.pumpWidget(MitraApp(sharedState: mitraState));
      await tester.pumpAndSettle();
      expect(find.text('Dimas Aditya'), findsOneWidget);

      await tester.ensureVisible(find.text('Terima Order'));
      await tester.tap(find.text('Terima Order'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Berangkat ke Lokasi Siswa'));
      await tester.tap(find.text('Berangkat ke Lokasi Siswa'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Saya Sudah Tiba di Lokasi'));
      await tester.tap(find.text('Saya Sudah Tiba di Lokasi'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Mulai Sesi Pelatihan (2 Jam)'));
      await tester.tap(find.text('Mulai Sesi Pelatihan (2 Jam)'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Selesai Latihan & Isi Nilai'));
      await tester.tap(find.text('Selesai Latihan & Isi Nilai'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      syncAll(mitraState);
      expect(siswaState.orders.first.stage, TripStage.completed);
      expect(mitraState.mitraWalletBalance, 468000);
      expect(mitraState.canWithdrawMitraWallet, isTrue);

      await tester.tap(find.text('Dompet'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cairkan ke Rekening Bank'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cairkan Rp 468.000'));
      await tester.pumpAndSettle();
      expect(mitraState.mitraWalletBalance, 0);

      // 4. Siswa membuka Jadwal Riwayat Pertemuan & memberi rating bintang ke Bambang Sugiantoro
      await tester.pumpWidget(UserApp(sharedState: siswaState));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jadwal'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Beri Rating Pelatih'));
      await tester.tap(find.text('Beri Rating Pelatih'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('rate-star-4')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('rate-submit-btn')));
      await tester.pumpAndSettle();
      expect(find.text('Penilaian Anda: 4/5 bintang'), findsOneWidget);
      syncAll(siswaState);
      expect(mitraState.mitraReviews, 9);
      expect(mitraState.mitraRating, 4.8);
    },
  );
}

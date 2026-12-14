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
      expect(find.text('Tunggu Konfirmasi LPK untuk Cairkan'), findsOneWidget);

      // =========================================================================
      // STEP 5: Driver aktifkan Online, terima order, jalankan kursus sampai SELESAI
      // =========================================================================
      await tester.tap(find.text('Order'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text('Online'), findsOneWidget);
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
      expect(sharedState.orders.first.payoutStatus, PayoutReviewStatus.awaitingLpk);
      expect(sharedState.mitraEscrowBalance, 468000);
      expect(sharedState.mitraAwaitingLpkBalance, 468000);
      expect(sharedState.mitraWalletBalance, 0);
      expect(sharedState.canWithdrawMitraWallet, isFalse);

      // Admin LPK konfirmasi hasil pelatihan beres -> dana otomatis cair ke Dompet Mitra
      sharedState.confirmLpkPayout(sharedState.orders.first.id);
      await tester.pumpAndSettle();
      expect(sharedState.mitraEscrowBalance, 0);
      expect(sharedState.mitraWalletBalance, 468000);
      expect(sharedState.canWithdrawMitraWallet, isTrue);

      // =========================================================================
      // STEP 6: Setelah Admin LPK cairkan, driver tarik Rp 468.000 ke rekening bank!
      // =========================================================================
      await tester.tap(find.text('Dompet'));
      await tester.pumpAndSettle();

      expect(find.text('Rp 468.000'), findsWidgets);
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
      expect(find.text('Online'), findsOneWidget);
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
      // Belum dikonfirmasi LPK -> dana masih ditahan di awaitingLpk
      expect(mitraState.mitraWalletBalance, 0);
      expect(mitraState.mitraAwaitingLpkBalance, 468000);
      expect(mitraState.canWithdrawMitraWallet, isFalse);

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

      // 5. Admin LPK buka Console -> cek rating & laporan -> klik Konfirmasi & Cairkan
      await tester.pumpWidget(ConsoleApp(sharedState: masterState));
      await tester.pumpAndSettle();
      final consoleFields = find.byType(TextField);
      await tester.enterText(consoleFields.at(0), 'superadmin@lpk-cij.id');
      await tester.enterText(consoleFields.at(1), 'SuperAdmin@CIJ2026');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mitra'));
      await tester.pumpAndSettle();
      final orderId = mitraState.orders.first.id;
      expect(find.byKey(ValueKey('lpk-payout-card-$orderId')), findsOneWidget);
      expect(find.textContaining('4★ • Baik & Profesional'), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('lpk-approve-payout-$orderId')));
      await tester.pumpAndSettle();
      syncAll(masterState);

      // 6. Saldo cair di CIJ Mitra + masuk notifikasi pro -> Mitra tarik Rp 468.000
      expect(mitraState.mitraWalletBalance, 468000);
      expect(mitraState.canWithdrawMitraWallet, isTrue);

      await tester.pumpWidget(MitraApp(sharedState: mitraState));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mitra-header-bell')));
      await tester.pumpAndSettle();
      expect(find.text('Dana Pelatihan Dicairkan Admin LPK!'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('notif-popup-close')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dompet'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cairkan ke Rekening Bank'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cairkan Rp 468.000'));
      await tester.pumpAndSettle();
      expect(mitraState.mitraWalletBalance, 0);
    },
  );

  testWidgets(
    'Live Order Notification, OTW Tracking Street View & Cross-App Rapor Sync',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final mitraState = AppState(enableSync: false);
      final siswaState = AppState(enableSync: false);

      void syncBoth(AppState source) {
        final snap = source.toSharedSnapshot();
        if (identical(source, mitraState)) {
          siswaState.mergeSharedSnapshot(snap);
        } else {
          mitraState.mergeSharedSnapshot(snap);
        }
      }

      // 1. Mitra login memakai UI resmi & aktifkan Online
      mitraState.login(
        name: 'Bambang Sugiantoro',
        email: 'mitra@lpk-cij.id',
        role: UserRole.mitra,
        phone: '0812-2600-1001',
      );
      mitraState.toggleMitraOnline(true);
      syncBoth(mitraState);

      // 2. Mount CIJ Mitra sambil menunggu order masuk (simulasi device Mitra terbuka)
      await tester.pumpWidget(MitraApp(sharedState: mitraState));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mitra-incoming-order-alert')), findsNothing);

      // 3. Siswa login & buat order ke Bambang Sugiantoro -> sync real-time ke Mitra!
      siswaState.login(
        name: 'Dimas Aditya',
        email: 'siswa@lpk-cij.id',
        role: UserRole.siswa,
        phone: '0812-3456-7890',
      );
      final instructor = siswaState.instructors.first;
      final pkg = siswaState.packages.first;
      siswaState.createBooking(
        instructor: instructor,
        package: pkg,
        date: DateTime(2026, 12, 10),
        timeSlot: '09:00 - 11:00 WIB',
        transmission: 'Manual (MT)',
        pickupAddress: 'Jl. Prof. Dr. HR Bunyamin No. 12, Purwokerto Utara',
      );
      syncBoth(siswaState);

      // Pump agar alert notifikasi order baru muncul di CIJ Mitra
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('mitra-incoming-order-alert')), findsOneWidget);
      expect(find.text('Notifikasi Order Baru Masuk!'), findsOneWidget);
      expect(find.byKey(const ValueKey('mitra-header-bell')), findsOneWidget);
      expect(find.textContaining('Dimas Aditya • '), findsOneWidget);

      // Mitra terima order & berangkat (OTW) -> sync ke Siswa
      await tester.ensureVisible(find.text('Terima Order'));
      await tester.tap(find.text('Terima Order'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Berangkat ke Lokasi Siswa'));
      await tester.tap(find.text('Berangkat ke Lokasi Siswa'));
      await tester.pumpAndSettle();
      syncBoth(mitraState);

      // 4. Siswa cek notifikasi OTW terhubung + buka tab Jadwal melihat status OTW live + mode Street View
      await tester.pumpWidget(UserApp(sharedState: siswaState));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('user-header-bell')));
      await tester.pumpAndSettle();
      expect(find.text('Mitra Sedang OTW Menjemput!'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('notif-popup-close')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jadwal'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Mitra Sedang OTW'), findsOneWidget);
      expect(find.byKey(const ValueKey('tracking-mode-streetview')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('tracking-mode-streetview')));
      await tester.tap(find.byKey(const ValueKey('tracking-mode-streetview')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Street View Lokasi Bambang Sugiantoro'), findsOneWidget);

      // 5. Mitra mengisi materi & nilai Pertemuan 1 = 80 + catatan -> sync ke Rapor Siswa
      await tester.pumpWidget(MitraApp(sharedState: mitraState));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nilai'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('mitra-eval-material-field')),
        'Pengenalan panel instrumen & kopling',
      );
      await tester.enterText(
        find.byKey(const ValueKey('mitra-eval-notes-field')),
        'Setir dan kontrol kopling stabil',
      );
      await tester.ensureVisible(find.text('Simpan & Kirim Nilai ke Rapor Siswa'));
      await tester.tap(find.text('Simpan & Kirim Nilai ke Rapor Siswa'));
      await tester.pumpAndSettle();
      syncBoth(mitraState);

      // 6. Siswa membuka tab Rapor -> Pelatihan & Pertemuan 1 menampilkan materi, nilai 80 & catatan instruktur
      await tester.pumpWidget(UserApp(sharedState: siswaState));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rapor'));
      await tester.pumpAndSettle();
      expect(find.text('Pelatihan & Nilai dari Instruktur'), findsOneWidget);
      expect(find.text('Kurikulum & Nilai dari Instruktur'), findsNothing);
      expect(find.text('Pertemuan 1'), findsOneWidget);
      expect(find.text('Pertemuan 2'), findsOneWidget);
      expect(find.textContaining('Pengenalan dan Ergonomi'), findsNothing);
      expect(find.text('Materi: Pengenalan panel instrumen & kopling'), findsOneWidget);
      expect(find.text('80'), findsOneWidget);
      expect(find.text('80.0'), findsOneWidget);
      expect(
        find.text('Catatan Instruktur: Setir dan kontrol kopling stabil'),
        findsOneWidget,
      );
      // 4 pertemuan tersisa masih 'Belum', tidak lagi 5 pertemuan 'Belum'
      expect(find.text('Belum'), findsNWidgets(4));
    },
  );

  testWidgets(
    'Package Multi-Session Schedule Planner (2x/day different areas, verified LPK, max 3x reschedule)',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final siswaState = AppState(enableSync: false);
      siswaState.login(
        name: 'Dimas Aditya',
        email: 'siswa@lpk-cij.id',
        role: UserRole.siswa,
        phone: '0812-3456-7890',
      );

      await tester.pumpWidget(UserApp(sharedState: siswaState));
      await tester.pumpAndSettle();

      // Buka detail Paket Regular (6x Latihan) -> Atur Jadwal Latihan
      await tester.ensureVisible(find.byKey(const ValueKey('deck-cta-PKG-MAN-REG')));
      await tester.tap(find.byKey(const ValueKey('deck-cta-PKG-MAN-REG')));
      await tester.pumpAndSettle();
      expect(find.text('Atur Jadwal Latihan'), findsOneWidget);
      await tester.tap(find.text('Atur Jadwal Latihan'));
      await tester.pumpAndSettle();

      expect(find.text('Atur Rencana Jadwal Latihan'), findsOneWidget);
      expect(find.byKey(const ValueKey('planner-rules-notice')), findsOneWidget);
      expect(find.textContaining('maksimal 3 kali'), findsOneWidget);

      // Buka Sesi #2 -> jadikan hari yang sama dgn Sesi #1 (2x sehari) & pilih area Sokaraja
      await tester.ensureVisible(find.byKey(const ValueKey('planner-session-1')));
      await tester.tap(find.byKey(const ValueKey('planner-session-1')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('planner-same-day-1')));
      await tester.tap(find.byKey(const ValueKey('planner-same-day-1')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('planner-area-1-Sokaraja')));
      await tester.tap(find.byKey(const ValueKey('planner-area-1-Sokaraja')));
      await tester.pumpAndSettle();
      expect(find.text('2x/hari'), findsWidgets);

      // Coba paksa Sesi #3 ke hari yang sama -> harus ditolak validasi max 2x/hari
      await tester.ensureVisible(find.byKey(const ValueKey('planner-session-2')));
      await tester.tap(find.byKey(const ValueKey('planner-session-2')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('planner-same-day-2')));
      await tester.tap(find.byKey(const ValueKey('planner-same-day-2')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Maksimal 2x latihan di hari yang sama'), findsOneWidget);

      // Lanjut pilih Instruktur / LPK terdekat -> Bayar -> Jadwal
      await tester.tap(find.byKey(const ValueKey('planner-find-instructor-cta')));
      await tester.pumpAndSettle();
      expect(find.text('LPK Citra Indotech Jaya (HQ)'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('planner-to-payment-cta')));
      await tester.pumpAndSettle();
      expect(find.text('Ringkasan Booking & Pembayaran'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('planner-pay-confirm-cta')));
      await tester.pumpAndSettle();
      expect(find.text('Booking & Pembayaran Berhasil!'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('planner-open-schedule-btn')));
      await tester.pumpAndSettle();
      expect(siswaState.orders.length, 1);
      final order = siswaState.orders.first;
      expect(order.scheduledSessions.length, 6);
      expect(order.scheduledSessions[1].area, 'Sokaraja');
      expect(find.text('Ubah Jadwal (Sisa 3/3x)'), findsOneWidget);

      // Verifikasi batas maksimal 3x ubah jadwal (reschedule)
      final baseDate = order.scheduledSessions.first.date;
      expect(
        siswaState.rescheduleOrderSession(
          orderId: order.id,
          sessionIndex: 0,
          newDate: baseDate.add(const Duration(days: 20)),
          newTimeSlot: '13:30 - 15:30 WIB',
          newArea: 'Purwokerto Timur',
        ),
        isNull,
      );
      expect(
        siswaState.rescheduleOrderSession(
          orderId: order.id,
          sessionIndex: 0,
          newDate: baseDate.add(const Duration(days: 21)),
          newTimeSlot: '13:30 - 15:30 WIB',
          newArea: 'Sokaraja',
        ),
        isNull,
      );
      expect(
        siswaState.rescheduleOrderSession(
          orderId: order.id,
          sessionIndex: 0,
          newDate: baseDate.add(const Duration(days: 22)),
          newTimeSlot: '16:00 - 18:00 WIB',
          newArea: 'Purwokerto Utara',
        ),
        isNull,
      );
      final fourthErr = siswaState.rescheduleOrderSession(
        orderId: order.id,
        sessionIndex: 0,
        newDate: baseDate.add(const Duration(days: 23)),
        newTimeSlot: '08:00 - 10:00 WIB',
        newArea: 'Purwokerto Utara',
      );
      expect(fourthErr, contains('Batas maksimal perubahan jadwal (3x)'));
    },
  );

  testWidgets(
    'SIM Theory Exam Flow: Select SIM C1 (>250cc) -> Register NIK -> Pay -> Pass 5 Questions -> Issue E-Certificate on Rapor',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final siswaState = AppState(enableSync: false);
      siswaState.login(
        name: 'Dimas Aditya',
        email: 'siswa@lpk-cij.id',
        role: UserRole.siswa,
        phone: '0812-3456-7890',
      );

      await tester.pumpWidget(UserApp(sharedState: siswaState));
      await tester.pumpAndSettle();

      // Buka Paket Pelatihan SIM -> ketuk kartu SIM C1 -> muncul Pop-up Detail -> Daftar & Uji Teori
      await tester.ensureVisible(find.byKey(const ValueKey('sim-package-cta-button')));
      await tester.tap(find.byKey(const ValueKey('sim-package-cta-button')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const ValueKey('sim-card-PKG-SIM-C1')));
      await tester.tap(find.byKey(const ValueKey('sim-card-PKG-SIM-C1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sim-detail-PKG-SIM-C1')), findsOneWidget);
      expect(find.text('Motor Besar (Moge) > 250 cc'), findsWidgets);

      await tester.ensureVisible(find.byKey(const ValueKey('sim-select-cta-PKG-SIM-C1')));
      await tester.tap(find.byKey(const ValueKey('sim-select-cta-PKG-SIM-C1')));
      await tester.pumpAndSettle();

      // Step 1: Registrasi Nama, NIK 16 digit, Alamat
      await tester.enterText(
        find.byKey(const ValueKey('sim-reg-nik')),
        '3302190102000001',
      );
      await tester.enterText(
        find.byKey(const ValueKey('sim-reg-address')),
        'Jl. Prof. Dr. HR Bunyamin No. 12, Purwokerto Utara',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('sim-to-payment-btn')));
      await tester.tap(find.byKey(const ValueKey('sim-to-payment-btn')));
      await tester.pumpAndSettle();

      // Step 2: Pembayaran -> Mulai kerjakan soal
      await tester.ensureVisible(find.byKey(const ValueKey('sim-pay-start-exam-btn')));
      await tester.tap(find.byKey(const ValueKey('sim-pay-start-exam-btn')));
      await tester.pumpAndSettle();

      // Step 3: Jawab benar semua 5 soal teori SIM C1 (indeks kunci: 0, 1, 1, 2, 0)
      const correctAnswers = [0, 1, 1, 2, 0];
      for (var q = 0; q < correctAnswers.length; q++) {
        final optKey = ValueKey('sim-q$q-opt-${correctAnswers[q]}');
        await tester.ensureVisible(find.byKey(optKey));
        await tester.tap(find.byKey(optKey));
        await tester.pumpAndSettle();

        final nextKey = q == correctAnswers.length - 1
            ? const ValueKey('sim-submit-exam-btn')
            : const ValueKey('sim-next-question-btn');
        await tester.ensureVisible(find.byKey(nextKey));
        await tester.tap(find.byKey(nextKey));
        await tester.pumpAndSettle();
      }

      // Step 4: Terbit E-Sertifikat LPK untuk dibawa ke Satpas
      expect(find.byKey(const ValueKey('sim-issued-ecert-card')), findsOneWidget);
      expect(find.text('LULUS TEORI SIM C1 • SKOR 100/100'), findsOneWidget);
      expect(find.text('3302190102000001'), findsOneWidget);
      expect(siswaState.simCertificates.length, 1);

      // Simpan & Lihat di Rapor -> muncul permanen di menu Rapor
      await tester.ensureVisible(find.byKey(const ValueKey('sim-cert-open-report-btn')));
      await tester.tap(find.byKey(const ValueKey('sim-cert-open-report-btn')));
      await tester.pumpAndSettle();
      expect(find.text('E-Sertifikat Pelatihan Teori SIM'), findsOneWidget);
      expect(find.text('E-Sertifikat SIM C1'), findsOneWidget);
    },
  );

  testWidgets(
    'Safety & Bad Rating Flow: Student Reports Sexual Harassment -> Payout Held (Pending), Sanction Issued & Radar Blocked',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final siswaState = AppState(enableSync: false);
      final mitraState = AppState(enableSync: false);
      final masterState = AppState(enableSync: false);

      void syncAll(AppState source) {
        final snap = source.toSharedSnapshot();
        for (final peer in [siswaState, mitraState, masterState]) {
          if (!identical(peer, source)) {
            peer.mergeSharedSnapshot(snap);
          }
        }
      }

      mitraState.login(
        name: 'Bambang Sugiantoro',
        email: 'mitra@lpk-cij.id',
        role: UserRole.mitra,
        phone: '0812-2600-1001',
      );
      mitraState.toggleMitraOnline(true);
      syncAll(mitraState);

      siswaState.login(
        name: 'Dimas Aditya',
        email: 'siswa@lpk-cij.id',
        role: UserRole.siswa,
        phone: '0812-3456-7890',
      );
      siswaState.createBooking(
        instructor: siswaState.instructors.first,
        package: siswaState.packages.first,
        date: DateTime(2026, 12, 16),
        timeSlot: '08:00 - 10:00 WIB',
        transmission: 'Manual (MT)',
        pickupAddress: 'Purwokerto Utara',
      );
      syncAll(siswaState);

      final orderId = mitraState.orders.first.id;
      mitraState.updateOrderStage(orderId, TripStage.accepted);
      mitraState.updateOrderStage(orderId, TripStage.completed);
      syncAll(mitraState);

      // Siswa menilai buruk (1★ + Mesum / Pelecehan Seksual) via UI dialog
      await tester.pumpWidget(UserApp(sharedState: siswaState));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jadwal'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Beri Rating Pelatih'));
      await tester.tap(find.text('Beri Rating Pelatih'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('rate-conduct-Mesum / Pelecehan Seksual')),
      );
      await tester.tap(
        find.byKey(const ValueKey('rate-conduct-Mesum / Pelecehan Seksual')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('rate-comment-field')),
        'Instruktur berperilaku tidak sopan selama sesi.',
      );
      await tester.tap(find.byKey(const ValueKey('rate-submit-btn')));
      await tester.pumpAndSettle();

      syncAll(siswaState);

      // Verifikasi dana Mitra DITAHAN (pending), tidak bisa ditarik, sanksi aktif, dan radar dibekukan
      expect(mitraState.orders.first.payoutStatus, PayoutReviewStatus.heldSanction);
      expect(mitraState.mitraWalletBalance, 0);
      expect(mitraState.mitraHeldSanctionBalance, 324000);
      expect(mitraState.canWithdrawMitraWallet, isFalse);
      expect(mitraState.currentMitraInstructor?.isSanctioned, isTrue);
      expect(mitraState.currentMitraInstructor?.isOnline, isFalse);
      expect(masterState.complaints.length, 1);

      // Buka CIJ Mitra -> tampil peringatan Sanksi & notifikasi sanksi di lonceng
      // serta notifikasi terhubung ke Admin/Master & Siswa
      expect(
        masterState
            .notificationsForRole(UserRole.admin)
            .any((n) => n.title.contains('DARURAT: Laporan Pelecehan')),
        isTrue,
      );
      expect(
        siswaState
            .notificationsForRole(UserRole.siswa)
            .any((n) => n.title.contains('Laporan Keamanan Diterima')),
        isTrue,
      );
      await tester.pumpWidget(MitraApp(sharedState: mitraState));
      await tester.pumpAndSettle();
      expect(find.text('Sanksi & Penahanan Dana Aktif'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('mitra-header-bell')));
      await tester.pumpAndSettle();
      expect(find.text('Dana Ditahan & Sanksi Aktif'), findsOneWidget);
    },
  );
}

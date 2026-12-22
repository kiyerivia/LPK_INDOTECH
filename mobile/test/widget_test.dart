import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lpk_indotech/apps/console_app.dart';
import 'package:lpk_indotech/apps/mitra_app.dart';
import 'package:lpk_indotech/apps/user_app.dart';
import 'package:lpk_indotech/config/app_version.dart';
import 'package:lpk_indotech/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Default LPKIndotechApp launches CIJ Driving cleanly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const LPKIndotechApp());
    await tester.pumpAndSettle();

    expect(find.text('CIJ Driving'), findsOneWidget);
    expect(find.text('Daftar Akun Driving'), findsOneWidget);
    expect(find.text(AppVersions.driving.shortLabel), findsOneWidget);
  });

  testWidgets(
    'App 1 (CIJ Driving): Sequential WA OTP -> Email OTP -> Register, 5x Lockout & Edit Profile',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const UserApp());
      await tester.pumpAndSettle();

      // 1. Open Register
      await tester.tap(find.text('Daftar Akun Driving'));
      await tester.pumpAndSettle();
      expect(find.text('Daftar Akun Baru'), findsOneWidget);
      expect(find.text('Pilihan Transmisi Belajar'), findsNothing);
      expect(find.text('Area Jemput Latihan'), findsNothing);

      // Fill Nama + WhatsApp and send WA OTP
      final regFields = find.byType(TextField);
      await tester.enterText(regFields.at(0), 'Rivia Putri');
      await tester.enterText(regFields.at(1), '081234567890');
      await tester.tap(find.text('Kirim OTP').first);
      await tester.pumpAndSettle();

      final waCodeWidget = tester.widget<Text>(
        find.textContaining('Kode OTP uji coba:'),
      );
      final waCode = RegExp(r'\d{6}').firstMatch(waCodeWidget.data!)!.group(0)!;
      await tester.enterText(
        find.widgetWithText(TextField, '6 digit kode'),
        waCode,
      );
      await tester.tap(find.text('Verifikasi'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

      // Fill Email and send Email OTP
      await tester.enterText(
        find.widgetWithText(TextField, 'nama@email.com'),
        'rivia.otp@gmail.com',
      );
      await tester.tap(find.text('Kirim OTP'));
      await tester.pumpAndSettle();

      final emailCodeWidget = tester.widget<Text>(
        find.textContaining('Kode OTP uji coba:'),
      );
      final emailCode = RegExp(
        r'\d{6}',
      ).firstMatch(emailCodeWidget.data!)!.group(0)!;
      await tester.enterText(
        find.widgetWithText(TextField, '6 digit kode'),
        emailCode,
      );
      await tester.tap(find.text('Verifikasi'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));

      // Enter password and create account
      await tester.enterText(
        find.widgetWithText(TextField, 'Minimal 6 karakter'),
        'Rivia@2026',
      );
      await tester.ensureVisible(find.text('Daftar'));
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();
      expect(find.text('Masuk'), findsOneWidget);

      // 2. Wrong login clears inputs & 5x wrong redirects to Forgot Password
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'INDOTECH');
      await tester.enterText(fields.at(1), 'Indotech@2026');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(fields.at(0)).controller?.text, isEmpty);
      expect(tester.widget<TextField>(fields.at(1)).controller?.text, isEmpty);

      for (int i = 0; i < 4; i++) {
        await tester.enterText(fields.at(0), 'salah@gmail.com');
        await tester.enterText(fields.at(1), 'wrongpass');
        await tester.tap(find.text('Masuk'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Lupa Kata Sandi'), findsOneWidget);
      await tester.tap(find.text('Kembali ke Halaman Masuk'));
      await tester.pumpAndSettle();

      // 3. Log in with newly verified account
      final loginFields = find.byType(TextField);
      await tester.enterText(loginFields.at(0), 'rivia.otp@gmail.com');
      await tester.enterText(loginFields.at(1), 'Rivia@2026');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      expect(
        find.text('Belum ada instruktur tersedia di area ini.'),
        findsOneWidget,
      );

      // Header menampilkan Profil Siswa + banner selamat datang futuristik di atas Pilihan Paket
      expect(find.byKey(const ValueKey('user-header-profile')), findsOneWidget);
      expect(find.text('Profil Siswa'), findsOneWidget);
      expect(find.byKey(const ValueKey('siswa-welcome-banner')), findsOneWidget);
      expect(find.text('CIJ DRIVE • NUSANTARA'), findsNothing);
      expect(
        find.text(
          'Hallo Rivia Putri, Selamat datang di platform pembelajaran dan pelatihan SIM',
        ),
        findsOneWidget,
      );
      expect(find.text('Kami hadir di seluruh Indonesia.'), findsOneWidget);

      // Pilihan Paket berada di posisi teratas, banner merah dihapus, Instruktur Terdekat di bawahnya
      expect(find.text('Belajar Mengemudi di Dekat Anda'), findsNothing);
      expect(find.text('Cari Instruktur'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Pilihan Paket')).dy,
        lessThan(tester.getTopLeft(find.text('Instruktur Terdekat')).dy),
      );

      // Test interactive floating Package Card Deck: no pill menu bar, CTA "Lihat Paket",
      // scroll stays put across flips/tabs, and tapping "Lihat Paket" opens full detail popup.
      await tester.drag(
        find.byKey(const PageStorageKey<String>('siswa-home-scroll')),
        const Offset(0, -24),
      );
      await tester.pumpAndSettle();
      final homeScroll = tester.widget<SingleChildScrollView>(
        find.byKey(const PageStorageKey<String>('siswa-home-scroll')),
      );
      final initialScrollOffset = homeScroll.controller!.offset;

      expect(
        find.byKey(const ValueKey('package-pill-PKG-MAN-BASIC')),
        findsNothing,
      );
      expect(find.text('Lihat Paket'), findsOneWidget);
      expect(find.text('6x Latihan'), findsWidgets);

      await tester.tap(find.byKey(const ValueKey('deck-dot-PKG-MAN-BASIC')));
      await tester.pumpAndSettle();
      expect(find.text('Basic / Melancarkan'), findsOneWidget);
      expect(find.text('4x Latihan'), findsWidgets);
      expect(homeScroll.controller!.offset, closeTo(initialScrollOffset, 0.5));

      await tester.tap(find.byKey(const ValueKey('deck-dot-PKG-MAN-ADV')));
      await tester.pumpAndSettle();
      expect(find.text('Advance'), findsWidgets);
      expect(find.text('Rp 1.050.000'), findsOneWidget);
      expect(homeScroll.controller!.offset, closeTo(initialScrollOffset, 0.5));

      // Tap "Lihat Paket" -> opens Popup Detail with complete unclipped copy
      await tester.tap(find.byKey(const ValueKey('deck-cta-PKG-MAN-ADV')));
      await tester.pumpAndSettle();
      expect(find.text('Keterangan Program'), findsOneWidget);
      expect(find.text('Materi & Fasilitas Pelatihan'), findsOneWidget);
      expect(
        find.textContaining(
          'Pemantapan teknik defensive driving, parkir paralel ruang sempit',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('detail-popup-close')));
      await tester.pumpAndSettle();
      expect(homeScroll.controller!.offset, closeTo(initialScrollOffset, 0.5));

      await tester.tap(find.byKey(const ValueKey('deck-dot-PKG-MAN-MAHIR')));
      await tester.pumpAndSettle();
      expect(find.text('Mahir'), findsWidgets);
      expect(find.text('Rp 1.950.000'), findsOneWidget);
      expect(homeScroll.controller!.offset, closeTo(initialScrollOffset, 0.5));

      // Switch to Paket Matic
      await tester.tap(find.byKey(const ValueKey('cat-tab-matic')));
      await tester.pumpAndSettle();
      expect(find.text('Lihat Paket'), findsOneWidget);
      expect(find.text('Rp 700.000'), findsOneWidget);
      expect(homeScroll.controller!.offset, closeTo(initialScrollOffset, 0.5));

      // Switch to Paket Combo (Combo 1 & Combo 2)
      await tester.tap(find.byKey(const ValueKey('cat-tab-combo')));
      await tester.pumpAndSettle();
      expect(find.text('Lihat Paket'), findsOneWidget);
      expect(find.text('10x Manual + 5x Matic'), findsWidgets);

      await tester.tap(find.byKey(const ValueKey('deck-dot-PKG-COMBO-2')));
      await tester.pumpAndSettle();
      expect(find.text('10x Manual + 10x Matic'), findsWidgets);
      expect(homeScroll.controller!.offset, closeTo(initialScrollOffset, 0.5));

      // Open dedicated SIM Training Sheet (8 separate SIM cards -> popup detail on tap)
      await tester.ensureVisible(
        find.byKey(const ValueKey('sim-package-cta-button')),
      );
      await tester.tap(find.byKey(const ValueKey('sim-package-cta-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sim-card-PKG-SIM-C')), findsOneWidget);
      expect(find.byKey(const ValueKey('sim-card-PKG-SIM-C1')), findsOneWidget);
      expect(find.byKey(const ValueKey('sim-card-PKG-SIM-A')), findsOneWidget);
      expect(find.byKey(const ValueKey('sim-card-PKG-SIM-AU')), findsOneWidget);
      expect(find.byKey(const ValueKey('sim-card-PKG-SIM-B1')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('sim-card-PKG-SIM-B1U')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('sim-card-PKG-SIM-B2')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('sim-card-PKG-SIM-B2U')),
        findsOneWidget,
      );
      expect(find.textContaining('Daftar & Uji Teori'), findsNothing);
      expect(find.textContaining('zig-zag'), findsNothing);

      // Tap SIM B1 Umum -> opens popup detail dialog
      await tester.ensureVisible(
        find.byKey(const ValueKey('sim-card-PKG-SIM-B1U')),
      );
      await tester.tap(find.byKey(const ValueKey('sim-card-PKG-SIM-B1U')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('sim-detail-PKG-SIM-B1U')),
        findsOneWidget,
      );
      expect(find.text('Daftar & Uji Teori SIM B1 Umum'), findsOneWidget);
      expect(find.text('Rp 400.000'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('sim-detail-close')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('sim-sheet-close')));
      await tester.pumpAndSettle();

      // Pastikan kartu yang dihapus & tombol demo tidak ada di UI
      expect(find.text('Sertifikat LPK'), findsNothing);
      expect(find.text('Pelatihan Tim'), findsNothing);
      expect(find.text('Gunakan akun demo untuk login'), findsNothing);

      // Lonceng notifikasi pojok kanan atas aktif di CIJ Driving (tanpa tombol akun)
      expect(find.byKey(const ValueKey('user-header-bell')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('user-header-bell')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('user-notifications-popup')),
        findsOneWidget,
      );
      expect(find.text('Pusat Notifikasi Siswa'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('notif-item-NTF-INIT-SISWA-1')));
      await tester.pumpAndSettle();
      expect(find.text('Semua notifikasi telah dibaca'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('notif-popup-close')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Rivia Putri'), findsWidgets);
      await tester.tap(find.text('Edit Profil Siswa'));
      await tester.pumpAndSettle();
      final editFields = find.byType(TextField);
      await tester.enterText(editFields.at(0), 'Rivia Beta');
      await tester.ensureVisible(find.text('Simpan Perubahan Profil'));
      await tester.tap(find.text('Simpan Perubahan Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Rivia Beta'), findsWidgets);
    },
  );

  testWidgets('App 2 (CIJ Mitra): Register Gate & Clean Beta State', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MitraApp());
    await tester.pumpAndSettle();

    expect(find.text('CIJ Mitra'), findsOneWidget);
    expect(find.text(AppVersions.partner.shortLabel), findsOneWidget);

    await tester.tap(find.text('Daftar Akun Mitra'));
    await tester.pumpAndSettle();
    expect(find.text('Daftar Mitra'), findsOneWidget);

    await tester.ensureVisible(
      find.textContaining('Masuk', findRichText: true).last,
    );
    await tester.tap(find.textContaining('Masuk', findRichText: true).last);
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'mitra');
    await tester.enterText(fields.at(1), 'Mitra@2026');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);
    expect(find.text('Rp 0'), findsOneWidget);
    expect(find.byKey(const ValueKey('mitra-header-profile')), findsOneWidget);
    expect(find.text('Profil Pelatih'), findsOneWidget);
    // Pojok kanan atas hanya lonceng notifikasi (tanpa tombol akun)
    expect(find.byIcon(Icons.logout_rounded), findsNothing);
    expect(find.byKey(const ValueKey('mitra-header-bell')), findsOneWidget);

    // Ketuk ikon notifikasi -> tampil pop-up ringkas tanpa badge Read/Unread; diketuk baru muncul detailnya
    await tester.tap(find.byKey(const ValueKey('mitra-header-bell')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('mitra-notifications-popup')),
      findsOneWidget,
    );
    expect(find.text('Pusat Notifikasi Mitra'), findsOneWidget);
    expect(find.text('Unread'), findsNothing);
    expect(find.text('Read'), findsNothing);
    expect(find.textContaining('Dana kursus akan otomatis cair'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('notif-item-NTF-INIT-1')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Dana kursus akan otomatis cair'),
      findsOneWidget,
    );
    expect(find.text('Semua notifikasi telah dibaca'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('notif-popup-close')));
    await tester.pumpAndSettle();
  });

  testWidgets('App 3 (CIJ Master): Register Gate & Clean Beta State', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ConsoleApp());
    await tester.pumpAndSettle();

    expect(find.text('CIJ Master'), findsOneWidget);
    expect(find.text(AppVersions.console.shortLabel), findsOneWidget);

    await tester.tap(find.text('Daftar Akun Master'));
    await tester.pumpAndSettle();
    expect(find.text('Ajukan Pendaftaran'), findsOneWidget);
    await tester.ensureVisible(
      find.textContaining('Masuk', findRichText: true).last,
    );
    await tester.tap(find.textContaining('Masuk', findRichText: true).last);
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'INDOTECH');
    await tester.enterText(fields.at(1), 'Indotech@2026');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('MASTER INDOTECH HQ'), findsOneWidget);
    // Header menampilkan Profil Master & lonceng notifikasi (tanpa tombol logout)
    expect(find.byKey(const ValueKey('console-header-profile')), findsOneWidget);
    expect(find.text('Profil Master'), findsOneWidget);
    expect(find.byIcon(Icons.logout_rounded), findsNothing);
    expect(find.byKey(const ValueKey('console-header-bell')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('console-header-bell')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('console-notifications-popup')),
      findsOneWidget,
    );
    expect(find.text('Pusat Notifikasi Master'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('notif-popup-close')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Master').last);
    await tester.pumpAndSettle();
    expect(find.text('Otoritas Verifikasi MASTER INDOTECH'), findsOneWidget);
    expect(find.text('Pengaturan Tarif & Bagi Hasil Otomatis'), findsOneWidget);
    final consoleLogoutBtn = find.byKey(
      const ValueKey('admin-config-logout-btn'),
    );
    await tester.ensureVisible(consoleLogoutBtn);
    await tester.tap(consoleLogoutBtn);
    await tester.pumpAndSettle();
    final fields2 = find.byType(TextField);
    await tester.enterText(fields2.at(0), 'superadmin');
    await tester.enterText(fields2.at(1), 'SuperAdmin@CIJ2026');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Verif LPK'), findsNothing);
    expect(find.text('Profil LPK'), findsOneWidget);
    expect(find.text('Rp 0'), findsWidgets);

    await tester.tap(find.text('Atur').last);
    await tester.pumpAndSettle();
    expect(find.text('Manajemen Akun Super Admin / LPK'), findsNothing);
    expect(find.text('+ Tambah Akun'), findsNothing);
    expect(find.text('Pengaturan Tarif & Bagi Hasil Otomatis'), findsNothing);
    expect(find.text('Kelola Wilayah Layanan Purwokerto'), findsOneWidget);
  });
}

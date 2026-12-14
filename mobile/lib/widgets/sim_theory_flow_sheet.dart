import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class _SimTheoryQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;

  const _SimTheoryQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

/// Complete SIM Theory Training & Certification Flow:
///   Step 0: Registrasi Peserta (Nama, NIK 16 digit, No HP, Alamat)
///   Step 1: Pembayaran Registrasi Uji Teori SIM
///   Step 2: Mengerjakan Soal Teori SIM (Pilihan Ganda sesuai golongan SIM)
///   Step 3: Hasil Ujian & Penerbitan E-Sertifikat LPK untuk dibawa ke Satpas SIM
class SimTheoryFlowSheet extends StatefulWidget {
  final AppState appState;
  final DrivingPackage simPackage;

  const SimTheoryFlowSheet({
    super.key,
    required this.appState,
    required this.simPackage,
  });

  @override
  State<SimTheoryFlowSheet> createState() => _SimTheoryFlowSheetState();
}

class _SimTheoryFlowSheetState extends State<SimTheoryFlowSheet> {
  static const List<String> _payments = [
    'QRIS Instan',
    'Virtual Account BCA',
    'GoPay / OVO / DANA',
  ];

  late final TextEditingController _nameCtrl;
  late final TextEditingController _nikCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late final List<_SimTheoryQuestion> _questions;

  int _step = 0;
  String _paymentMethod = _payments.first;
  String? _formError;

  // Quiz state
  int _questionIdx = 0;
  late List<int?> _answers;
  int _lastScore = 0;
  int _lastCorrect = 0;
  SimExamCertificate? _issuedCert;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.appState.userName);
    _nikCtrl = TextEditingController();
    _phoneCtrl = TextEditingController(
      text: widget.appState.userPhone.isNotEmpty
          ? widget.appState.userPhone
          : '0812-3456-7890',
    );
    _addressCtrl = TextEditingController(
      text: widget.appState.studentAddress.isNotEmpty
          ? widget.appState.studentAddress
          : widget.appState.studentLocation,
    );
    _questions = _buildQuestionsFor(widget.simPackage.id);
    _answers = List<int?>.filled(_questions.length, null);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nikCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  List<_SimTheoryQuestion> _buildQuestionsFor(String simPackageId) {
    // 2 core Indonesian traffic regulation questions + 3 category-specific questions = 5 questions
    const coreQuestions = [
      _SimTheoryQuestion(
        question:
            'Apa arti marka garis putih utuh (tidak terputus) yang membujur di tengah jalan raya?',
        options: [
          'Dilarang melintasi marka atau mendahului kendaraan lain',
          'Diperbolehkan mendahului jika jalan sepi',
          'Khusus area parkir sementara',
          'Menandakan jalur khusus putar balik',
        ],
        correctIndex: 0,
      ),
      _SimTheoryQuestion(
        question:
            'Kendaraan manakah yang WAJIB mendapatkan hak utama (prioritas pertama) di jalan raya menurut UU LLAJ?',
        options: [
          'Kendaraan pribadi yang terburu-buru',
          'Kendaraan pemadam kebakaran dan ambulans yang sedang bertugas',
          'Kendaraan angkutan barang logistik',
          'Kendaraan yang membunyikan klakson paling keras',
        ],
        correctIndex: 1,
      ),
    ];

    if (simPackageId == 'PKG-SIM-C') {
      return [
        ...coreQuestions,
        const _SimTheoryQuestion(
          question:
              'SIM C diperuntukkan bagi pengendara sepeda motor dengan kapasitas silinder mesin maksimal berapa?',
          options: [
            'Hingga 250 cc ke bawah',
            'Di atas 250 cc hingga 500 cc',
            'Di atas 500 cc',
            'Semua kendaraan roda empat',
          ],
          correctIndex: 0,
        ),
        const _SimTheoryQuestion(
          question:
              'Kewajiban pengendara sepeda motor saat berkendara di siang hari menurut UU No. 22 Tahun 2009 adalah...',
          options: [
            'Menyalakan lampu hazard terus-menerus',
            'Menyalakan lampu utama (headlamp) dan mengenakan helm standar SNI',
            'Menggunakan lajur paling kanan di jalan raya',
            'Melepas spion agar lebih ramping',
          ],
          correctIndex: 1,
        ),
        const _SimTheoryQuestion(
          question:
              'Teknik pengereman paling aman saat mengendarai sepeda motor di jalan basah adalah...',
          options: [
            'Menarik rem depan secara mendadak sekuat tenaga',
            'Hanya mengandalkan rem belakang hingga ban terkunci',
            'Mengombinasikan rem depan dan belakang secara halus bertahap',
            'Mematikan mesin saat sedang melaju',
          ],
          correctIndex: 2,
        ),
      ];
    }

    if (simPackageId == 'PKG-SIM-C1') {
      return [
        ...coreQuestions,
        const _SimTheoryQuestion(
          question:
              'SIM C1 diwajibkan untuk pengendara sepeda motor roda dua berkapasitas silinder mesin...',
          options: [
            'Di bawah 150 cc',
            'Di atas 250 cc hingga 500 cc (motor besar / moge)',
            'Khusus mobil penumpang pribadi',
            'Khusus sepeda listrik tanpa pedal',
          ],
          correctIndex: 1,
        ),
        const _SimTheoryQuestion(
          question:
              'Salah satu syarat kepemilikan SIM C1 sesuai peraturan Korlantas adalah telah memiliki SIM C sekurang-kurangnya...',
          options: [
            '1 bulan',
            '3 bulan',
            '12 bulan sejak SIM C diterbitkan',
            'Tidak perlu memiliki SIM C sebelumnya',
          ],
          correctIndex: 2,
        ),
        const _SimTheoryQuestion(
          question:
              'Saat melibas turunan panjang dengan motor besar (moge) berkapasitas > 250 cc, langkah paling aman adalah...',
          options: [
            'Memanfaatkan engine brake gigi rendah disertai pengereman bertahap',
            'Menarik kopling terus-menerus agar motor meluncur bebas',
            'Menggunakan gigi tertinggi sepanjang turunan',
            'Menyalakan lampu jauh agar kendaraan lain minggir',
          ],
          correctIndex: 0,
        ),
      ];
    }

    if (simPackageId.contains('SIM-B')) {
      return [
        ...coreQuestions,
        const _SimTheoryQuestion(
          question:
              'Mengapa pengemudi kendaraan berat (SIM B1/B2) wajib mewaspadai area blind spot saat berbelok?',
          options: [
            'Karena dimensi panjang & tinggi kendaraan menyembunyikan motor/pejalan kaki di sisi samping dan belakang',
            'Karena kendaraan berat tidak membutuhkan spion samping',
            'Agar dapat berbelok lebih cepat di persimpangan sempit',
            'Hanya berlaku saat berkendara di malam hari',
          ],
          correctIndex: 0,
        ),
        const _SimTheoryQuestion(
          question:
              'Untuk mencegah rem blong (brake fade) pada truk atau bus di jalan menurun curam, pengemudi wajib...',
          options: [
            'Menetralkan persneling supaya hemat bahan bakar',
            'Menggunakan gigi rendah serta exhaust brake / retarder secara terukur',
            'Menginjak pedal rem terus-menerus tanpa jeda',
            'Menambah kecepatan agar cepat sampai bawah',
          ],
          correctIndex: 1,
        ),
        const _SimTheoryQuestion(
          question:
              'Menurut aturan keselamatan lalu lintas, berapa lama waktu mengemudi maksimal sebelum pengemudi angkutan barang/bus wajib beristirahat minimal 30 menit?',
          options: [
            'Setiap 4 jam mengemudi berturut-turut',
            'Setiap 10 jam mengemudi',
            'Setiap 12 jam mengemudi',
            'Tidak ada batasan jam istirahat',
          ],
          correctIndex: 0,
        ),
      ];
    }

    // SIM A & SIM A Umum
    return [
      ...coreQuestions,
      const _SimTheoryQuestion(
        question:
            'Kapan lampu hazard (lampu darurat) pada mobil boleh dinyalakan sesuai ketentuan lalu lintas?',
        options: [
          'Saat hujan deras sambil tetap melaju kencang',
          'Saat lurus di persimpangan jalan',
          'Hanya saat kendaraan berhenti atau dalam kondisi darurat (mogok/kecelakaan)',
          'Saat ingin mendahului kendaraan lain',
        ],
        correctIndex: 2,
      ),
      const _SimTheoryQuestion(
        question:
            'Dari sisi manakah pengemudi mobil wajib mendahului kendaraan lain di jalan raya Indonesia?',
        options: [
          'Dari bahu jalan sebelah kiri',
          'Dari sisi kanan dengan memastikan pandangan bebas dan menyalakan sein kanan',
          'Dari sisi mana saja selama klakson dibunyikan',
          'Tepat di tikungan tajam agar lebih cepat',
        ],
        correctIndex: 1,
      ),
      _SimTheoryQuestion(
        question: simPackageId == 'PKG-SIM-AU'
            ? 'Sebagai pengemudi angkutan penumpang (SIM A Umum), hal terpenting saat menaikkan atau menurunkan penumpang adalah...'
            : 'Langkah keselamatan wajib sebelum mulai mengemudikan mobil penumpang (SIM A) adalah...',
        options: simPackageId == 'PKG-SIM-AU'
            ? const [
                'Berhenti mendadak di tengah lajur kanan',
                'Menepi aman di tempat pemberhentian yang diizinkan dan menyalakan sein kiri',
                'Menurunkan penumpang saat lampu merah menyala di tengah jalan',
                'Tidak perlu memperhatikan sepeda motor dari arah belakang',
              ]
            : const [
                'Mengenakan sabuk keselamatan, mengatur posisi duduk, dan memeriksa spion',
                'Langsung menancap gas tanpa memeriksa blind spot',
                'Menyalakan lampu hazard selama perjalanan',
                'Menyetel spion menghadap penuh ke badan mobil sendiri',
              ],
        correctIndex: simPackageId == 'PKG-SIM-AU' ? 1 : 0,
      ),
    ];
  }

  void _validateRegistrationAndNext() {
    final name = _nameCtrl.text.trim();
    final nik = _nikCtrl.text.trim();
    final address = _addressCtrl.text.trim();
    if (name.length < 3) {
      setState(() => _formError = 'Nama lengkap wajib diisi minimal 3 karakter.');
      return;
    }
    if (!RegExp(r'^\d{16}$').hasMatch(nik)) {
      setState(() => _formError = 'Nomor NIK wajib terdiri dari 16 digit angka e-KTP.');
      return;
    }
    if (address.length < 6) {
      setState(() => _formError = 'Alamat lengkap sesuai e-KTP wajib diisi.');
      return;
    }
    setState(() {
      _formError = null;
      _step = 1;
    });
  }

  void _submitExam() {
    if (_answers.any((a) => a == null)) {
      final missing = _answers.indexWhere((a) => a == null) + 1;
      setState(() {
        _formError = 'Soal nomor $missing belum dijawab. Lengkapi semua soal dulu.';
        _questionIdx = missing - 1;
      });
      return;
    }

    int correct = 0;
    for (var i = 0; i < _questions.length; i++) {
      if (_answers[i] == _questions[i].correctIndex) {
        correct++;
      }
    }
    final score = ((correct / _questions.length) * 100).round();
    SimExamCertificate? cert;
    if (score >= 70) {
      cert = widget.appState.recordSimExamCertificate(
        simPackage: widget.simPackage,
        participantName: _nameCtrl.text.trim(),
        nik: _nikCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        score: score,
        correctAnswers: correct,
        totalQuestions: _questions.length,
        paymentMethod: _paymentMethod,
      );
    }

    setState(() {
      _formError = null;
      _lastCorrect = correct;
      _lastScore = score;
      _issuedCert = cert;
      _step = 3;
    });
  }

  void _retryExam() {
    setState(() {
      _answers = List<int?>.filled(_questions.length, null);
      _questionIdx = 0;
      _formError = null;
      _step = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pkg = widget.simPackage;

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
              // Header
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
                            color: const Color(0xFF282320),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.quiz_rounded,
                            color: Color(0xFFF3C64F),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Uji Teori ${pkg.name}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${pkg.transmissionTag} • ${formatRupiah(pkg.price)}',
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
                          key: const ValueKey('sim-flow-close-btn'),
                          onPressed: () => Navigator.of(context).pop(false),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildStepIndicator(),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Scrollable body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_formError != null) ...[
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.danger.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            _formError!,
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                      if (_step == 0) _buildRegistrationStep(),
                      if (_step == 1) _buildPaymentStep(),
                      if (_step == 2) _buildQuizStep(),
                      if (_step == 3) _buildCertificateStep(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    const labels = ['Data Diri', 'Bayar', 'Soal', 'E-Sertifikat'];
    return Row(
      children: List.generate(labels.length, (i) {
        final active = i == _step;
        final done = i < _step;
        return Expanded(
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done
                      ? AppColors.emerald
                      : active
                          ? const Color(0xFF282320)
                          : AppColors.borderSubtle,
                ),
                alignment: Alignment.center,
                child: done
                    ? const Icon(Icons.check, size: 11, color: Colors.white)
                    : Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: active
                              ? const Color(0xFFF3C64F)
                              : AppColors.textMuted,
                        ),
                      ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  labels[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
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

  Widget _buildRegistrationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF1DF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.amber.withValues(alpha: 0.4)),
          ),
          child: const Text(
            'Program pelatihan SIM ini khusus pengerjaan soal teori lalu lintas (bukan ujian lintasan praktik). Data e-KTP akan dicetak pada E-Sertifikat LPK untuk dibawa ke Satpas SIM.',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 11.5,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 14),

        const Text(
          'Nama Lengkap (sesuai e-KTP)',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        TextField(
          key: const ValueKey('sim-reg-name'),
          controller: _nameCtrl,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.person_rounded, size: 18),
            hintText: 'Masukkan nama lengkap...',
          ),
        ),
        const SizedBox(height: 12),

        const Text(
          'Nomor NIK (16 Digit e-KTP)',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        TextField(
          key: const ValueKey('sim-reg-nik'),
          controller: _nikCtrl,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(16),
          ],
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.credit_card_rounded, size: 18),
            hintText: 'Contoh: 3302190102000001',
          ),
        ),
        const SizedBox(height: 12),

        const Text(
          'Nomor HP / WhatsApp',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        TextField(
          key: const ValueKey('sim-reg-phone'),
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.phone_rounded, size: 18),
            hintText: '08xxxxxxxxxx',
          ),
        ),
        const SizedBox(height: 12),

        const Text(
          'Alamat Lengkap (sesuai e-KTP)',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        TextField(
          key: const ValueKey('sim-reg-address'),
          controller: _addressCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.home_rounded, size: 18),
            hintText: 'Jl. ..., RT/RW, Kecamatan, Kabupaten/Kota',
          ),
        ),
        const SizedBox(height: 18),

        NeonButton(
          key: const ValueKey('sim-to-payment-btn'),
          label: 'Lanjut ke Pembayaran',
          icon: Icons.arrow_forward_rounded,
          color: AppColors.primary,
          width: double.infinity,
          onPressed: _validateRegistrationAndNext,
        ),
      ],
    );
  }

  Widget _buildPaymentStep() {
    final pkg = widget.simPackage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ringkasan Registrasi Peserta',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              InfoRow(
                icon: Icons.badge_rounded,
                label: 'Golongan SIM',
                value: '${pkg.name} (${pkg.transmissionTag})',
              ),
              InfoRow(
                icon: Icons.person_rounded,
                label: 'Nama',
                value: _nameCtrl.text.trim(),
              ),
              InfoRow(
                icon: Icons.credit_card_rounded,
                label: 'NIK',
                value: _nikCtrl.text.trim(),
              ),
              InfoRow(
                icon: Icons.location_on_rounded,
                label: 'Alamat',
                value: _addressCtrl.text.trim(),
              ),
              const Divider(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Biaya Pelatihan & E-Sertifikat',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatRupiah(pkg.price),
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
        const SizedBox(height: 14),

        const Text(
          'Pilih Metode Pembayaran',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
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
        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              flex: 2,
              child: NeonButton(
                label: 'Kembali',
                outlined: true,
                onPressed: () => setState(() => _step = 0),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: NeonButton(
                key: const ValueKey('sim-pay-start-exam-btn'),
                label: 'Bayar & Mulai Soal',
                icon: Icons.play_arrow_rounded,
                color: AppColors.emerald,
                onPressed: () => setState(() {
                  _formError = null;
                  _step = 2;
                }),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuizStep() {
    final q = _questions[_questionIdx];
    final selectedOpt = _answers[_questionIdx];
    final isLast = _questionIdx == _questions.length - 1;
    final answeredCount = _answers.where((a) => a != null).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Soal ${_questionIdx + 1} dari ${_questions.length}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Terjawab: $answeredCount/${_questions.length}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (_questionIdx + 1) / _questions.length,
            minHeight: 6,
            backgroundColor: AppColors.borderSubtle,
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
          ),
        ),
        const SizedBox(height: 14),

        GlassCard(
          padding: const EdgeInsets.all(15),
          child: Text(
            q.question,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 12),

        ...List.generate(q.options.length, (i) {
          final picked = selectedOpt == i;
          const letter = ['A', 'B', 'C', 'D'];
          return GestureDetector(
            key: ValueKey('sim-q$_questionIdx-opt-$i'),
            onTap: () => setState(() {
              _answers[_questionIdx] = i;
              _formError = null;
            }),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: picked
                    ? AppColors.primary.withValues(alpha: 0.10)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: picked ? AppColors.primary : AppColors.borderSubtle,
                  width: picked ? 1.6 : 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: picked
                          ? AppColors.primary
                          : AppColors.backgroundAlt,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      letter[i],
                      style: TextStyle(
                        color: picked ? Colors.white : AppColors.textPrimary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      q.options[i],
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12.5,
                        fontWeight: picked ? FontWeight.w700 : FontWeight.w500,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),

        Row(
          children: [
            if (_questionIdx > 0) ...[
              Expanded(
                flex: 2,
                child: NeonButton(
                  label: 'Sebelumnya',
                  outlined: true,
                  onPressed: () => setState(() => _questionIdx--),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              flex: 3,
              child: NeonButton(
                key: ValueKey(
                  isLast ? 'sim-submit-exam-btn' : 'sim-next-question-btn',
                ),
                label: isLast ? 'Selesai & Nilai Ujian' : 'Soal Berikutnya',
                icon: isLast
                    ? Icons.fact_check_rounded
                    : Icons.arrow_forward_rounded,
                color: isLast ? AppColors.emerald : AppColors.primary,
                onPressed: () {
                  if (selectedOpt == null) {
                    setState(() {
                      _formError =
                          'Pilih salah satu jawaban terlebih dahulu sebelum lanjut.';
                    });
                    return;
                  }
                  if (!isLast) {
                    setState(() {
                      _formError = null;
                      _questionIdx++;
                    });
                  } else {
                    _submitExam();
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCertificateStep() {
    final passed = _lastScore >= 70 && _issuedCert != null;
    if (!passed) {
      return Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.refresh_rounded,
              color: AppColors.danger,
              size: 34,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Skor Anda $_lastScore / 100 ($_lastCorrect/${_questions.length} benar)',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Nilai minimal kelulusan teori SIM adalah 70/100. Anda dapat mengulang pengerjaan soal secara gratis sampai lulus.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          NeonButton(
            key: const ValueKey('sim-retry-exam-btn'),
            label: 'Ulangi Kerjakan Soal (Gratis)',
            icon: Icons.replay_rounded,
            color: AppColors.primary,
            width: double.infinity,
            onPressed: _retryExam,
          ),
        ],
      );
    }

    final cert = _issuedCert!;
    return Column(
      children: [
        Container(
          key: const ValueKey('sim-issued-ecert-card'),
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.amber.withValues(alpha: 0.7),
              width: 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              const Icon(
                Icons.workspace_premium_rounded,
                color: AppColors.amber,
                size: 46,
              ),
              const SizedBox(height: 6),
              const Text(
                'E-SERTIFIKAT PELATIHAN TEORI SIM',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF946200),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'LPK CITRA INDOTECH JAYA • TERVERIFIKASI',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Divider(height: 20),
              Text(
                cert.participantName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              StatusPill(
                label: 'LULUS TEORI ${cert.simName} • SKOR ${cert.score}/100',
                color: AppColors.emerald,
                icon: Icons.verified_rounded,
              ),
              const SizedBox(height: 12),
              InfoRow(
                icon: Icons.confirmation_number_rounded,
                label: 'No. Sertifikat',
                value: cert.certificateNumber,
              ),
              InfoRow(
                icon: Icons.credit_card_rounded,
                label: 'NIK',
                value: cert.nik,
              ),
              InfoRow(
                icon: Icons.location_on_rounded,
                label: 'Alamat',
                value: cert.address,
              ),
              InfoRow(
                icon: Icons.calendar_today_rounded,
                label: 'Terbit',
                value: cert.issuedDateLabel,
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.backgroundAlt,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Tunjukkan atau cetak E-Sertifikat LPK ini sebagai kelengkapan berkas saat pengurusan SIM di Satpas Polres.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        NeonButton(
          key: const ValueKey('sim-cert-open-report-btn'),
          label: 'Simpan & Lihat di Rapor',
          icon: Icons.workspace_premium_rounded,
          color: AppColors.primary,
          width: double.infinity,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}

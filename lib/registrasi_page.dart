// lib/registrasi_page.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'gabungan_page.dart';
import 'intro_page.dart';
import 'gabungan_souvenir_photobox_page.dart';

class RegistrasiPage extends StatefulWidget {
  const RegistrasiPage({super.key});

  @override
  State<RegistrasiPage> createState() => _RegistrasiPageState();
}

class _RegistrasiPageState extends State<RegistrasiPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final namaController = TextEditingController();
  final alamatController = TextEditingController();
  final emailController = TextEditingController();
  final teleponController = TextEditingController();
  final hubunganController = TextEditingController();

  late final AnimationController _petalController;
  late final AnimationController _formAnimController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _slideAnimation;

  late final List<_FallingLove> _loves;

  @override
  void initState() {
    super.initState();

    _petalController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _formAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _formAnimController,
      curve: Curves.easeIn,
    );
    _slideAnimation = Tween<double>(begin: 40, end: 0).animate(
      CurvedAnimation(parent: _formAnimController, curve: Curves.easeOutCubic),
    );
    _formAnimController.forward();

    final random = Random();
    _loves = List.generate(
      20,
      (i) => _FallingLove(
        left: random.nextDouble() * 400,
        delay: Duration(milliseconds: random.nextInt(2500)),
        duration: Duration(seconds: 7 + random.nextInt(4)),
        vsync: this,
      ),
    );
    for (final love in _loves) {
      love.start();
    }
  }

  @override
  void dispose() {
    _petalController.dispose();
    _formAnimController.dispose();
    namaController.dispose();
    alamatController.dispose();
    emailController.dispose();
    teleponController.dispose();
    hubunganController.dispose();
    for (final love in _loves) {
      love.dispose();
    }
    super.dispose();
  }

  Widget _bokeh(double size, Color color, double top, double left) {
    return Positioned(
      top: top,
      left: left,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  // ------------------ SAFER NAVIGATION & DATA PREP ------------------
  Future<void> _onLanjutPressed() async {
    if (!_formKey.currentState!.validate()) return;
    if (!mounted) return;

    // trim input values
    final nama = namaController.text.trim();
    final alamat = alamatController.text.trim();
    final email = emailController.text.trim();
    final telepon = teleponController.text.trim();
    final hubungan = hubunganController.text.trim();

    // Debug print: lihat di console apa yang dikirim
    debugPrint(
      '>> Registrasi: nama=$nama, alamat=$alamat, email=$email, telepon=$telepon, hubungan=$hubungan',
    );

    // Buka halaman pilihan souvenir+photobox
    try {
      final resultRaw = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const GabunganSouvenirPhotoboxPage(),
        ),
      );

      if (resultRaw == null) {
        debugPrint('>> Pilihan souv/photobox dibatalkan oleh user.');
        return;
      }

      // Validasi struktural result - kita harapkan Map dengan 'souvenir' dan 'photobox'
      if (resultRaw is! Map) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Format data pilihan tidak valid.")),
        );
        debugPrint('>> Hasil dari selection bukan Map : $resultRaw');
        return;
      }

      final Map result = resultRaw as Map;

      final souvenir = result['souvenir'];
      final photobox = result['photobox'];

      // Validasi souvenir minimal: ada id & name
      if (souvenir == null || souvenir is! Map || souvenir['id'] == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Mohon pilih souvenir sebelum melanjutkan."),
          ),
        );
        debugPrint('>> souvenir invalid: $souvenir');
        return;
      }

      // photobox boleh null (opsional), tapi bila ada harus sbg Map
      if (photobox != null && photobox is! Map) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Format photobox tidak valid.")),
        );
        debugPrint('>> photobox invalid: $photobox');
        return;
      }

      debugPrint(
        '>> Pilihan OK. souvenirId=${souvenir['id']}, photobox=${photobox?['slotId']}',
      );

      // Lanjut ke halaman gabungan (di sana proses penyimpanan dilakukan)
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GabunganPage(
            nama: nama,
            alamat: alamat,
            email: email,
            telepon: telepon,
            hubungan: hubungan,
            souvenirData: Map<String, dynamic>.from(souvenir),
            photoboxData: photobox == null
                ? null
                : Map<String, dynamic>.from(photobox),
          ),
        ),
      );
    } catch (err, st) {
      debugPrint('>> ERROR saat navigasi/persiapan data: $err');
      debugPrint('$st');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $err')));
    }
  }

  // ------------------ UI BUILD ------------------
  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.pink.shade50, Colors.pink.shade200],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          ..._loves.map(
            (love) => AnimatedBuilder(
              animation: love.controller,
              builder: (context, child) {
                final height = MediaQuery.of(context).size.height;
                final progress = love.controller.value;
                return Positioned(
                  top: progress * height,
                  left: love.left + sin(progress * pi * 2) * 25,
                  child: Opacity(
                    opacity: (1 - progress) * 0.35,
                    child: Transform.rotate(
                      angle: sin(progress * pi * 2) * 0.5,
                      child: Icon(
                        Icons.favorite,
                        color: Colors.pinkAccent.withOpacity(0.35),
                        size: 16 + 6 * sin(progress * pi),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          _bokeh(140, Colors.white, -30, -50),
          _bokeh(100, Colors.white, 120, media.width - 80),
          _bokeh(180, Colors.white, 480, -40),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _petalController,
                builder: (_, __) {
                  return CustomPaint(
                    painter: _FallingPetalPainter(_petalController.value),
                    child: const SizedBox.expand(),
                  );
                },
              ),
            ),
          ),
          FadeTransition(
            opacity: _fadeAnimation,
            child: AnimatedBuilder(
              animation: _slideAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _slideAnimation.value),
                  child: child,
                );
              },
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 40,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.94),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.pinkAccent.withOpacity(0.12),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(28),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          const Text(
                            "Registrasi Tamu 💌",
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.pinkAccent,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.info_outline,
                                color: Colors.pinkAccent,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  "Catatan: Satu undangan maksimal untuk 2 tamu.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: Colors.black54,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          _buildTextField(
                            namaController,
                            "Nama",
                            Icons.person,
                            "Nama wajib diisi",
                          ),
                          const SizedBox(height: 14),
                          _buildTextField(
                            alamatController,
                            "Alamat",
                            Icons.home,
                            "Alamat wajib diisi",
                          ),
                          const SizedBox(height: 14),
                          _buildTextField(
                            emailController,
                            "Email",
                            Icons.email,
                            "Email wajib diisi",
                            keyboardType: TextInputType.emailAddress,
                            validatorCustom: (value) {
                              final email = value?.trim() ?? '';

                              if (!RegExp(
                                r'^[a-zA-Z0-9._%+-]+@gmail\.com$',
                              ).hasMatch(email)) {
                                return "Email harus @gmail.com";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          _buildTextField(
                            teleponController,
                            "No. Telepon",
                            Icons.phone,
                            "Telepon wajib diisi",
                            keyboardType: TextInputType.phone,
                            validatorCustom: (value) {
                              final phone = value?.trim() ?? '';

                              // Cek apakah kosong
                              if (phone.isEmpty) {
                                return "Telepon wajib diisi";
                              }

                              // Cek apakah hanya angka
                              if (!RegExp(r'^[0-9]+$').hasMatch(phone)) {
                                return "Nomor telepon hanya boleh angka";
                              }

                              // Cek minimal 11 dan maksimal 13 digit
                              if (phone.length < 11 || phone.length > 13) {
                                return "Periksa lagi no telepon anda";
                              }

                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          _buildTextField(
                            hubunganController,
                            "Hubungan dengan mempelai Pria/Wanita",
                            Icons.favorite,
                            "Hubungan wajib diisi",
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.pinkAccent,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 6,
                              ),
                              onPressed: _onLanjutPressed,
                              child: const Text(
                                "Lanjut ➜",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton.icon(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const IntroPage(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.arrow_back_ios,
                              color: Colors.pinkAccent,
                            ),
                            label: const Text(
                              "Kembali",
                              style: TextStyle(
                                color: Colors.pinkAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
    String requiredMessage, {
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validatorCustom,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: (value) {
        if (value == null || value.trim().isEmpty) return requiredMessage;
        if (validatorCustom != null) return validatorCustom(value.trim());
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.pinkAccent),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.pink.shade100),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.pinkAccent, width: 2),
        ),
      ),
    );
  }
}

class _FallingPetalPainter extends CustomPainter {
  final double progress;
  _FallingPetalPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.pink.shade100.withOpacity(0.6);
    for (int i = 0; i < 8; i++) {
      final x = (size.width / 8) * i + (progress * 50 * (i.isEven ? 1 : -1));
      final y = (progress * size.height + i * 80) % size.height;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 10, height: 16),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FallingPetalPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _FallingLove {
  final double left;
  final Duration delay;
  final Duration duration;
  final TickerProvider vsync;
  late final AnimationController controller;

  _FallingLove({
    required this.left,
    required this.delay,
    required this.duration,
    required this.vsync,
  }) {
    controller = AnimationController(vsync: vsync, duration: duration);
  }

  void start() => Future.delayed(delay, () => controller.repeat());
  void dispose() => controller.dispose();
}

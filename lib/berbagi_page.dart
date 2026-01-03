import 'dart:math';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'pesan_page.dart';

class BerbagiPage extends StatefulWidget {
  final String nama, alamat, email, telepon, hubungan;

  const BerbagiPage({
    super.key,
    required this.nama,
    required this.alamat,
    required this.email,
    required this.telepon,
    required this.hubungan,
  });

  @override
  State<BerbagiPage> createState() => _BerbagiPageState();
}

class _BerbagiPageState extends State<BerbagiPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  final Random _random = Random();
  final int _jumlahLove = 25; // jumlah lope acak

  @override
  void initState() {
    super.initState();

    // Animasi fade-in konten utama
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    // Popup otomatis setelah 7 detik
    Future.delayed(const Duration(seconds: 7), () {
      if (mounted) _showThankYouDialog(context);
    });
  }

  void _showThankYouDialog(BuildContext context) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.bottomSlide,
      title: "Terima Kasih 💝",
      desc:
          "Kamu sudah berbagi kebahagiaan bersama kami!\n\nSemoga rezekimu makin lancar 🥰",
      btnOkText: "Tutup",
      btnOkColor: Colors.pinkAccent,
      btnOkOnPress: () {},
    ).show();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // 🌸 Background gradasi lembut
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.pink.shade50, Colors.pink.shade200],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // 💕 Lope jatuh random
          ...List.generate(_jumlahLove, (index) {
            final left = _random.nextDouble() * screenW;
            final size = 16.0 + _random.nextDouble() * 18;
            final opacity = 0.2 + _random.nextDouble() * 0.5;
            final duration = Duration(seconds: 6 + _random.nextInt(6));
            final delay = Duration(milliseconds: _random.nextInt(4000));

            return AnimatedFallingLove(
              left: left,
              screenHeight: screenH,
              duration: duration,
              delay: delay,
              size: size,
              opacity: opacity,
            );
          }),

          // 🌷 Konten utama
          FadeTransition(
            opacity: _fadeAnimation,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Sedikit Berbagi 💞",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.pinkAccent,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),

                    // Kartu QR
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),
                          QrImageView(
                            data:
                                "https://ibb.co.com/gbg5ffSQ", // bisa diganti link QR kamu
                            size: 160,
                            backgroundColor: Colors.white,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "Scan QR ini untuk berbagi kebahagiaan 💗",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Tombol lanjut ➜
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.favorite, color: Colors.white),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pinkAccent,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 6,
                        ),
                        onPressed: () {
                          Future.delayed(const Duration(milliseconds: 500), () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PesanPage(
                                  nama: widget.nama,
                                  alamat: widget.alamat,
                                  email: widget.email,
                                  telepon: widget.telepon,
                                  hubungan: widget.hubungan,
                                ),
                              ),
                            );
                          });
                        },
                        label: const Text(
                          "Lanjut ➜",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget lope jatuh lembut 💖
class AnimatedFallingLove extends StatefulWidget {
  final double left;
  final double screenHeight;
  final Duration duration;
  final Duration delay;
  final double size;
  final double opacity;

  const AnimatedFallingLove({
    super.key,
    required this.left,
    required this.screenHeight,
    required this.duration,
    required this.delay,
    required this.size,
    required this.opacity,
  });

  @override
  State<AnimatedFallingLove> createState() => _AnimatedFallingLoveState();
}

class _AnimatedFallingLoveState extends State<AnimatedFallingLove>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _position;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: widget.duration);
    _position = Tween<double>(begin: -50, end: widget.screenHeight + 50).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );

    Future.delayed(widget.delay, () {
      if (mounted) _controller.repeat();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        double horizontalSwing = sin(_controller.value * 2 * pi) * 20;
        return Positioned(
          left: widget.left + horizontalSwing,
          top: _position.value,
          child: Opacity(
            opacity: widget.opacity,
            child: Icon(
              Icons.favorite,
              color: Colors.pinkAccent,
              size: widget.size,
            ),
          ),
        );
      },
    );
  }
}

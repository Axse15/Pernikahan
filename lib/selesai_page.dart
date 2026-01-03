import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'intro_page.dart';

class SelesaiPage extends StatefulWidget {
  const SelesaiPage({Key? key}) : super(key: key);

  @override
  State<SelesaiPage> createState() => _SelesaiPageState();
}

class _SelesaiPageState extends State<SelesaiPage> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late final List<_Petal> _petals;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _fadeController.forward();

    // 🌸 Efek love jatuh acak seperti di IntroPage
    final random = Random();
    _petals = List.generate(
      25,
      (index) => _Petal(
        left: random.nextDouble() * 380,
        delay: Duration(milliseconds: 300 * random.nextInt(15)),
        vsync: this,
        duration: Duration(seconds: 7 + random.nextInt(5)),
      ),
    );

    for (final p in _petals) {
      p.startFalling();
    }
  }

  @override
  void dispose() {
    for (final p in _petals) {
      p.dispose();
    }
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          // 💗 Background gradasi lembut
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFF7FA), Color(0xFFFFE5EC)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // 💞 Efek love jatuh
          ..._petals.map(
            (p) => AnimatedBuilder(
              animation: p.controller,
              builder: (context, child) {
                final progress = p.controller.value;
                return Positioned(
                  top: progress * height,
                  left: p.left + sin(progress * pi * 2) * 30,
                  child: Opacity(
                    opacity: (1 - progress) * 0.35,
                    child: Transform.rotate(
                      angle: sin(progress * pi * 2) * 0.6,
                      child: Icon(
                        Icons.favorite,
                        color: Colors.pinkAccent.withOpacity(0.35),
                        size: 18 + 6 * sin(progress * pi),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // 🌸 Konten utama
          FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite, size: 80, color: Colors.pinkAccent),
                  const SizedBox(height: 20),
                  Text(
                    "Terima Kasih 💖",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dancingScript(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: Colors.pinkAccent,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Atas doa, kehadiran, dan pesan hangat yang telah Anda berikan.\n"
                    "Semoga kebahagiaan dan cinta selalu menyertai kita semua 🌸",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.black87,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const IntroPage()),
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.home, color: Colors.white),
                    label: Text(
                      "Kembali ke Beranda",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEA7186),
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      elevation: 5,
                      shadowColor: Colors.pinkAccent.withOpacity(0.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 💕 Class efek love jatuh
class _Petal {
  final double left;
  final Duration delay;
  final Duration duration;
  final TickerProvider vsync;
  late final AnimationController controller;

  _Petal({
    required this.left,
    required this.delay,
    required this.vsync,
    required this.duration,
  }) {
    controller = AnimationController(vsync: vsync, duration: duration);
  }

  void startFalling() {
    Future.delayed(delay, () {
      controller.repeat();
    });
  }

  void dispose() {
    controller.dispose();
  }
}

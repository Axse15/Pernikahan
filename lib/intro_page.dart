import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'registrasi_page.dart';

class IntroPage extends StatefulWidget {
  const IntroPage({super.key});

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late AnimationController _leafController;
  late Animation<Offset> _leftLeafAnimation;
  late Animation<Offset> _rightLeafAnimation;
  late final List<_Petal> _petals;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _leafController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _leftLeafAnimation =
        Tween<Offset>(begin: const Offset(-1.5, 0), end: Offset.zero).animate(
          CurvedAnimation(parent: _leafController, curve: Curves.easeOutBack),
        );

    _rightLeafAnimation =
        Tween<Offset>(begin: const Offset(1.5, 0), end: Offset.zero).animate(
          CurvedAnimation(parent: _leafController, curve: Curves.easeOutBack),
        );

    _leafController.forward();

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

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    for (final p in _petals) {
      p.dispose();
    }
    _controller.dispose();
    _leafController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 💗 Background gradasi lembut
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFFE5EC),
                  Color(0xFFFFC1D0),
                  Color(0xFFFFEEF2),
                ],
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
                final height = MediaQuery.of(context).size.height;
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

          // 🌹 Konten utama
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Registrasi Undangan',
                    style: GoogleFonts.poppins(
                      color: Colors.pinkAccent,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Fadiah',
                    style: GoogleFonts.dancingScript(
                      fontSize: 70,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFB24C63),
                      height: 1.1,
                    ),
                  ),
                  Text(
                    '&',
                    style: GoogleFonts.poppins(
                      fontSize: 40,
                      fontWeight: FontWeight.w600,
                      color: Colors.pinkAccent,
                    ),
                  ),
                  Text(
                    'Trisna',
                    style: GoogleFonts.dancingScript(
                      fontSize: 70,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFB24C63),
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'Dengan penuh cinta 💖\n'
                    'Terimakasih atas antusiasnya untuk\n'
                    'menghadiri acara pernikahan kami\n'
                    'Silahkan registrasi dibawah ini 🌸',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: Colors.black87,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 50),
                  ElevatedButton.icon(
                    onPressed: () {
                      for (final p in _petals) {
                        p.stop();
                      }
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegistrasiPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit, color: Colors.white),
                    label: Text(
                      'Registrasi',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 17,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEA7186),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(40),
                      ),
                      shadowColor: Colors.pinkAccent.withOpacity(0.4),
                      elevation: 6,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 🎧 Tombol Admin di pojok kanan atas
          Positioned(
            top: 40,
            right: 20,
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, '/admin-login');
              },
              child: const Icon(
                Icons.favorite,
                size: 25,
                color: Colors.pinkAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 💞 Class efek love jatuh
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

  void stop() {
    controller.stop();
  }

  void dispose() {
    controller.dispose();
  }
}

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'selesai_page.dart';

class PesanPage extends StatefulWidget {
  final String nama, alamat, email, telepon, hubungan;

  const PesanPage({
    super.key,
    required this.nama,
    required this.alamat,
    required this.email,
    required this.telepon,
    required this.hubungan,
  });

  @override
  State<PesanPage> createState() => _PesanPageState();
}

class _PesanPageState extends State<PesanPage>
    with SingleTickerProviderStateMixin {
  final pesanController = TextEditingController();

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  final Random _random = Random();
  final int _jumlahLove = 25; // jumlah love acak

  @override
  void initState() {
    super.initState();
    // Animasi fade in untuk konten utama
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  Future<void> kirimData() async {
    await FirebaseFirestore.instance.collection('tamu_kondangan').add({
      'nama': widget.nama,
      'alamat': widget.alamat,
      'email': widget.email,
      'telepon': widget.telepon,
      'hubungan': widget.hubungan,
      'pesan': pesanController.text,
      'waktu': FieldValue.serverTimestamp(),
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    pesanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // 🌸 Gradasi latar lembut
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.pink.shade50, Colors.pink.shade200],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // 💕 Lope-lope random jatuh
          ...List.generate(_jumlahLove, (index) {
            final left = _random.nextDouble() * screenW;
            final size = 16.0 + _random.nextDouble() * 18;
            final opacity = 0.2 + _random.nextDouble() * 0.4;
            final duration = Duration(seconds: 6 + _random.nextInt(5));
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
                  children: [
                    const Text(
                      "Kesan & Pesan 💌",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.pinkAccent,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),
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
                      child: TextField(
                        controller: pesanController,
                        maxLines: 6,
                        decoration: InputDecoration(
                          labelText: "Tuliskan kesan & pesanmu di sini 💌",
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.send, color: Colors.white),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pinkAccent,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 6,
                          shadowColor: Colors.pink.shade200,
                        ),
                        onPressed: () async {
                          await kirimData();
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SelesaiPage(),
                            ),
                          );
                        },
                        label: const Text(
                          "Selesai ✅",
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

/// Widget animasi lope jatuh lembut 💖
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
    _position = Tween<double>(
      begin: -50,
      end: widget.screenHeight + 50,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));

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
        final horizontalSwing = sin(_controller.value * 2 * pi) * 20;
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

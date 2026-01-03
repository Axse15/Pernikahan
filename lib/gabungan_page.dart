// lib/gabungan_page.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'selesai_page.dart';
import 'services/firestore_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

class GabunganPage extends StatefulWidget {
  final String nama, alamat, email, telepon, hubungan;

  // data dari gabungan_souvenir_photobox_page
  final Map<String, dynamic>? souvenirData;
  final Map<String, dynamic>? photoboxData;

  const GabunganPage({
    super.key,
    required this.nama,
    required this.alamat,
    required this.email,
    required this.telepon,
    required this.hubungan,
    this.souvenirData,
    this.photoboxData,
  });

  @override
  State<GabunganPage> createState() => _GabunganPageState();
}

class _GabunganPageState extends State<GabunganPage>
    with TickerProviderStateMixin {
  String _selectedSection = "";
  final TextEditingController pesanController = TextEditingController();

  final FirestoreService _fs = FirestoreService();

  bool _isSubmitting = false;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late List<_FallingLove> _loves;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: Duration(milliseconds: 800));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    _loves = List.generate(20, (i) => _FallingLove(this));
  }

  @override
  void dispose() {
    pesanController.dispose();
    _controller.dispose();
    for (var heart in _loves) {
      heart.dispose();
    }
    super.dispose();
  }

  // ===============================================================
  // 🔥 FIX BESAR DI SINI — method yang benar = registerTamuGabungan()
  // ===============================================================
  Future<void> kirimData() async {
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      await _fs.registerTamuGabungan(
        nama: widget.nama,
        alamat: widget.alamat,
        email: widget.email,
        telepon: widget.telepon,
        hubungan: widget.hubungan,
        pesan: pesanController.text,

        // souvenir
        souvenirId: widget.souvenirData?["id"],
        souvenirName: widget.souvenirData?["name"],

        // photobox
        photoboxSlotId: widget.photoboxData?["slotId"],
        photoboxTime: widget.photoboxData?["time"],
      );

      _showThankYouDialog(context);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SelesaiPage()),
      );
    } catch (e, st) {
      print("🔥 ERROR saat kirimData(): $e");
      print("🔥 STACK TRACE:");
      print(st);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal mengirim data: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showThankYouDialog(BuildContext context) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.bottomSlide,
      title: "Terima Kasih 💝",
      desc: "Kamu sudah berbagi kebahagiaan bersama kami!\n\nSemoga rezekimu makin lancar 🥰",
      btnOkText: "Tutup",
      btnOkColor: Colors.pinkAccent,
      btnOkOnPress: () {},
    ).show();
  }

  Widget _buildBerbagiContent() {
    Future.delayed(Duration(seconds: 6), () {
      if (mounted && _selectedSection == "berbagi") {
        _showThankYouDialog(context);
      }
    });

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        children: [
          Text(
            "Sedikit Berbagi 💞",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.pinkAccent,
            ),
          ),
          SizedBox(height: 20),
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 12)],
            ),
            child: QrImageView(
              data: "https://example.com/donasi-or-qr",
              size: 160,
              backgroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPesanContent() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        children: [
          Text(
            "Kesan & Pesan 💌",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.pinkAccent,
            ),
          ),
          SizedBox(height: 20),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 12)],
            ),
            child: TextField(
              controller: pesanController,
              maxLines: 6,
              decoration: InputDecoration(
                labelText: "Tuliskan kesan & pesanmu di sini 💌",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async => await kirimData(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent,
                padding: EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: _isSubmitting
                  ? SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      "Selesai ✅",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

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
          ..._loves.map((heart) => heart.build(context)),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: size.height - 100),
                child: Column(
                  children: [
                    SizedBox(height: 60),

                    // tombol mode
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedSection = "berbagi";
                                _controller.forward(from: 0);
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: _selectedSection == "berbagi"
                                    ? Colors.pinkAccent
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 8,
                                  )
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  "Hadiah Cinta 💞",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: _selectedSection == "berbagi"
                                        ? Colors.white
                                        : Colors.pinkAccent,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedSection = "pesan";
                                _controller.forward(from: 0);
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: _selectedSection == "pesan"
                                    ? Colors.pinkAccent
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 8,
                                  )
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  "💌 Ucapan Manis",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: _selectedSection == "pesan"
                                        ? Colors.white
                                        : Colors.pinkAccent,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 20),

                    AnimatedSwitcher(
                      duration: Duration(milliseconds: 400),
                      child: _selectedSection == ""
                          ? Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Text(
                                "Mau Kirim Ucapan Manis 💌 atau Hadiah Cinta 💞",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          : _selectedSection == "berbagi"
                              ? _buildBerbagiContent()
                              : _buildPesanContent(),
                    ),

                    SizedBox(height: 40),

                    Align(
                      alignment: Alignment.topLeft,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.arrow_back_ios_new_rounded, size: 16),
                        label: Text("Kembali"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.pinkAccent,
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

// ============================================================
// Animasi Love jatuh
// ============================================================
class _FallingLove {
  late AnimationController controller;
  final Random random = Random();
  final TickerProvider vsync;

  late double left, size, opacity, endY, driftX;
  late int duration;

  _FallingLove(this.vsync) {
    reset();
    controller = AnimationController(
      vsync: vsync,
      duration: Duration(milliseconds: duration),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          reset();
          controller.forward(from: 0);
        }
      });

    controller.forward(from: random.nextDouble());
  }

  void reset() {
    left = random.nextDouble() * 400;
    size = 20 + random.nextDouble() * 20;
    opacity = 0.3 + random.nextDouble() * 0.4;
    duration = 6000 + random.nextInt(4000);
    endY = 800 + random.nextDouble() * 400;
    driftX = -30 + random.nextDouble() * 60;
  }

  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final progress = controller.value;
        final top = progress * endY;
        final leftPos = left + sin(progress * pi * 2) * driftX;

        return Positioned(
          top: top,
          left: leftPos,
          child: Opacity(
            opacity: opacity,
            child: Icon(Icons.favorite,
                color: Colors.pinkAccent.withOpacity(opacity), size: size),
          ),
        );
      },
    );
  }

  void dispose() => controller.dispose();
}

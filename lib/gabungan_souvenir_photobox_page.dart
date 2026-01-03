// lib/gabungan_souvenir_photobox_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'services/firestore_service.dart';

class GabunganSouvenirPhotoboxPage extends StatefulWidget {
  const GabunganSouvenirPhotoboxPage({Key? key}) : super(key: key);

  @override
  State<GabunganSouvenirPhotoboxPage> createState() =>
      _GabunganSouvenirPhotoboxPageState();
}

class _GabunganSouvenirPhotoboxPageState
    extends State<GabunganSouvenirPhotoboxPage> {
  final FirestoreService _fs = FirestoreService();

  String? _selectedSouvenirId;
  String? _selectedSouvenirName;

  String? _selectedPhotoboxSlotId;
  String? _selectedPhotoboxTime;

  // ---------------------------
  Color get pink => const Color(0xFFE91E63); // Pink utama
  Color get softPink => const Color(0xFFFFE4EC); // Lembut
  Color get pinkBorder => const Color(0xFFF8BBD0); // Border

  // ---------------------------
  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: Color(0xFF444444),
        ),
      ),
    );
  }

  // ---------------------------
  Widget _souvenirCard() {
    if (_selectedSouvenirId == null) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: softPink,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: pinkBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(Icons.card_giftcard, color: pink, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Souvenir terpilih:\n${_selectedSouvenirName ?? "-"}',
              style: const TextStyle(
                fontSize: 16,
                height: 1.3,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          Column(
            children: [
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedSouvenirId = null;
                    _selectedSouvenirName = null;
                  });
                },
                child: Text("Ganti", style: TextStyle(color: pink)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------
  Widget _photoboxCard() {
    if (_selectedPhotoboxSlotId == null) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: softPink,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: softPink),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          const Icon(Icons.photo_camera, color: Colors.pink, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Voucher Photobox:\n${_selectedPhotoboxTime ?? "-"}',
              style: const TextStyle(
                fontSize: 16,
                height: 1.3,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          Column(
            children: [
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedPhotoboxSlotId = null;
                    _selectedPhotoboxTime = null;
                  });
                },
                child: const Text(
                  "Ganti",
                  style: TextStyle(color: Colors.pink),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedPhotoboxSlotId = null;
                    _selectedPhotoboxTime = null;
                  });
                },
                child: const Text(
                  "Hapus",
                  style: TextStyle(color: Colors.pink),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------
  Future<void> _showKonfirmasiPopup(Map<String, dynamic> result) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            "Konfirmasi Pilihan",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              "• Souvenir: ${_selectedSouvenirName ?? "-"}\n"
              "• Photobox: ${_selectedPhotoboxTime ?? "-"}",
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
          ),
          actions: [
            TextButton(
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.pop(ctx),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: pink,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Konfirmasi"),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context, result);
              },
            ),
          ],
        );
      },
    );
  }

  // ---------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Pilih Souvenir & Voucher Photobox',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: pink,
        elevation: 3,
      ),

      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ===================== SOUVENIR
                    _sectionTitle("Souvenir * (wajib dipilih)"),

                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: _fs.streamSouvenirs(),
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (!snap.hasData || snap.data!.docs.isEmpty) {
                          return const Text("Belum ada souvenir tersedia.");
                        }

                        final docs = snap.data!.docs;

                        final availableDocs = docs.where((d) {
                          final raw = d.data()['stock'];
                          final stock = raw is int
                              ? raw
                              : int.tryParse(raw.toString()) ?? 0;
                          return stock > 0;
                        }).toList();

                        if (_selectedSouvenirId == null) {
                          return _buildDropdown(
                            items: availableDocs.map((d) {
                              final name = d.data()['name'] ?? "-";
                              return DropdownMenuItem(
                                value: d.id,
                                child: Text(name.toString()),
                              );
                            }).toList(),
                            hint: "Pilih souvenir",
                            onChanged: (val) {
                              if (val == null) return;
                              final doc = availableDocs.firstWhere(
                                (e) => e.id == val,
                              );

                              setState(() {
                                _selectedSouvenirId = val;
                                _selectedSouvenirName = doc
                                    .data()['name']
                                    ?.toString();
                              });
                            },
                          );
                        }

                        return _souvenirCard();
                      },
                    ),

                    const SizedBox(height: 28),

                    // ===================== PHOTOBOX
                    _sectionTitle("Voucher Photobox (opsional)"),

                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: _fs.streamPhotoboxSlots(),
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (!snap.hasData || snap.data!.docs.isEmpty) {
                          return const Text("Belum ada voucher photobox.");
                        }

                        final docs = snap.data!.docs;

                        final availableDocs = docs.where((d) {
                          final data = d.data();
                          final stockRaw = data["stock"];
                          final stock = stockRaw is int
                              ? stockRaw
                              : int.tryParse(stockRaw.toString()) ?? 0;

                          final booked = data["booked_by"];
                          return stock > 0 &&
                              (booked == null ||
                                  booked.toString().trim().isEmpty);
                        }).toList();

                        if (_selectedPhotoboxSlotId == null) {
                          return _buildDropdown(
                            items: availableDocs.map((d) {
                              final time = d.data()['time'] ?? "-";
                              return DropdownMenuItem(
                                value: d.id,
                                child: Text(time.toString()),
                              );
                            }).toList(),
                            hint: "Pilih voucher photobox",
                            onChanged: (val) {
                              if (val == null) return;
                              final doc = availableDocs.firstWhere(
                                (e) => e.id == val,
                              );

                              setState(() {
                                _selectedPhotoboxSlotId = val;
                                _selectedPhotoboxTime = doc
                                    .data()['time']
                                    ?.toString();
                              });
                            },
                          );
                        }

                        return _photoboxCard();
                      },
                    ),

                    const SizedBox(height: 30),

                    // ===================== RINGKASAN
                    _sectionTitle("Ringkasan Pilihan"),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Souvenir: ${_selectedSouvenirName ?? "-"}"),
                          const SizedBox(height: 8),
                          Text("Photobox: ${_selectedPhotoboxTime ?? "-"}"),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            // ========================= BUTTON BAWAH
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, null),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: pink),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text("Kembali", style: TextStyle(color: pink)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: pink,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      if (_selectedSouvenirId == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text(
                              "Silakan pilih souvenir terlebih dahulu.",
                            ),
                            backgroundColor: Colors.red.shade400,
                          ),
                        );
                        return;
                      }

                      final result = {
                        "souvenir": {
                          "id": _selectedSouvenirId,
                          "name": _selectedSouvenirName,
                        },
                        "photobox": _selectedPhotoboxSlotId == null
                            ? null
                            : {
                                "slotId": _selectedPhotoboxSlotId,
                                "time": _selectedPhotoboxTime,
                              },
                      };

                      _showKonfirmasiPopup(result);
                    },
                    child: const Text("Konfirmasi Pilihan"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ======================= DROPDOWN BARU (Elegant)
  Widget _buildDropdown({
    required List<DropdownMenuItem<String>> items,
    required String hint,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: softPink,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: pinkBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        decoration: const InputDecoration(border: InputBorder.none),
        hint: Text(hint),
        items: items,
        onChanged: onChanged,
      ),
    );
  }
}
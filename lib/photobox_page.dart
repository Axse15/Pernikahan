import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'services/firestore_service.dart';

class PhotoboxPage extends StatefulWidget {
  const PhotoboxPage({Key? key}) : super(key: key);

  @override
  State<PhotoboxPage> createState() => _PhotoboxPageState();
}

class _PhotoboxPageState extends State<PhotoboxPage> {
  final FirestoreService _fs = FirestoreService();

  String? _selectedSlotId;
  String? _selectedTime;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pilih Voucher Photobox"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _fs.streamPhotoboxSlots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Belum ada voucher photobox"));
          }

          final docs = snapshot.data!.docs;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Jika belum memilih slot, tampilkan daftar voucher
                if (_selectedSlotId == null)
                  Expanded(
                    child: ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final slot = docs[index];
                        final slotId = slot.id;
                        final time = slot['time'] ?? "-";
                        final stock = slot['stock'] ?? 0;

                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          child: ListTile(
                            title: Text(
                              time,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text("Sisa voucher: $stock"),
                            trailing: stock > 0
                                ? ElevatedButton(
                                    onPressed: () {
                                      setState(() {
                                        _selectedSlotId = slotId;
                                        _selectedTime = time;
                                      });
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.pinkAccent,
                                    ),
                                    child: const Text("Pilih"),
                                  )
                                : const Text(
                                    "Habis",
                                    style: TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold),
                                  ),
                          ),
                        );
                      },
                    ),
                  ),

                // Jika sudah memilih, tampilkan kartu pilihan
                if (_selectedSlotId != null)
                  Card(
                    color: Colors.pink.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Voucher Photobox: $_selectedTime",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              // Kembali ke list tanpa pop
                              setState(() {
                                _selectedSlotId = null;
                                _selectedTime = null;
                              });
                            },
                            child: const Text("Edit"),
                          ),
                          TextButton(
                            onPressed: () {
                              // Batalkan → kembali ke list (tidak keluar halaman)
                              setState(() {
                                _selectedSlotId = null;
                                _selectedTime = null;
                              });
                            },
                            child: const Text("Batalkan"),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                // Tombol konfirmasi pilihan
                if (_selectedSlotId != null)
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, {
                        "slotId": _selectedSlotId,
                        "time": _selectedTime,
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pinkAccent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                    ),
                    child: const Text(
                      "Pilih Voucher",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

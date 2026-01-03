// lib/souvenir_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'services/firestore_service.dart';

class SouvenirPage extends StatefulWidget {
  const SouvenirPage({Key? key}) : super(key: key);

  @override
  State<SouvenirPage> createState() => _SouvenirPageState();
}

class _SouvenirPageState extends State<SouvenirPage> {
  final FirestoreService _fs = FirestoreService();
  String? _selectedId;
  String? _selectedName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Souvenir'),
        backgroundColor: Colors.pinkAccent,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _fs.streamSouvenirs(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return const Center(child: Text('Belum ada souvenir tersedia'));
          }

          final docs = snap.data!.docs;

          // Filter hanya stock > 0
          final availableDocs = docs.where((d) {
            return (d.data()['stock'] ?? 0) > 0;
          }).toList();

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_selectedId == null) ...[
                  const Text('Pilih salah satu souvenir:'),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _selectedId,
                    items: availableDocs.map((d) {
                      final name = d.data()['name'] ?? '-';

                      return DropdownMenuItem(
                        value: d.id,
                        child: Text(name), // stok tidak ditampilkan
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val == null) return;
                      final doc = docs.firstWhere((e) => e.id == val);

                      setState(() {
                        _selectedId = val;
                        _selectedName = doc.data()['name'] as String?;
                      });
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // Tampilkan pilihan yang sudah dipilih
                if (_selectedId != null)
                  Card(
                    color: Colors.pink.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Souvenir Terpilih: $_selectedName',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              // Edit → kembalikan ke dropdown
                              setState(() {
                                _selectedId = null;
                                _selectedName = null;
                              });
                            },
                            child: const Text('Edit'),
                          ),
                          TextButton(
                            onPressed: () {
                              // Batalkan → hapus pilihan dan kembali ke dropdown
                              setState(() {
                                _selectedId = null;
                                _selectedName = null;
                              });
                            },
                            child: const Text('Batalkan'),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                // Tombol pilih souvenir (hanya tampil kalau sudah pilih)
                if (_selectedId != null)
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, {
                        'id': _selectedId,
                        'name': _selectedName,
                      });
                    },
                    child: const Text('Pilih Souvenir'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

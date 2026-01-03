// lib/admin/photobox_admin.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';

class PhotoboxAdmin extends StatelessWidget {
  PhotoboxAdmin({Key? key}) : super(key: key);

  final FirestoreService _fs = FirestoreService();

  String _formatTime(dynamic raw) {
    if (raw == null) return '-';
    if (raw is Timestamp) {
      try {
        return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(raw.toDate());
      } catch (_) {
        return raw.toDate().toString();
      }
    }
    return raw.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('Data Photobox'),
        backgroundColor: Colors.pinkAccent,
        foregroundColor: Colors.white,
        elevation: 3,
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _fs.streamPhotoboxSlots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text("Gagal memuat data"));
          }

          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return const Center(child: Text("Belum ada slot photobox"));
          }

          final docs = snap.data!.docs;

          // ====================================================
          // 🔢 Hitung total sisa voucher
          // ====================================================
          int totalVoucher = 0;

          for (var d in docs) {
            final data = d.data();
            final raw = data['stock'];
            final stock = raw == null
                ? 0
                : (raw is int ? raw : int.tryParse(raw.toString()) ?? 0);

            totalVoucher += stock;
          }

          return Column(
            children: [
              // ====================================================
              // 🌸 Summary Total Voucher
              // ====================================================
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.pink.shade50,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.pinkAccent.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pinkAccent.withOpacity(0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      "Total Sisa Voucher Photobox",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.pink.shade700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "$totalVoucher Voucher",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.pinkAccent.shade400,
                      ),
                    ),
                  ],
                ),
              ),

              // ====================================================
              // 📄 List Slot Photobox (data original, tanpa sortir)
              // ====================================================
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ListView.separated(
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      final d = docs[idx];
                      final data = d.data();

                      final time = _formatTime(data['time']);

                      final stockRaw = data['stock'];
                      final stock = stockRaw == null
                          ? 0
                          : (stockRaw is int
                              ? stockRaw
                              : int.tryParse(stockRaw.toString()) ?? 0);

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.pinkAccent.withOpacity(0.15),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.pinkAccent.withOpacity(0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),

                          leading: CircleAvatar(
                            radius: 26,
                            backgroundColor: Colors.pinkAccent.withOpacity(0.12),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.pinkAccent,
                              size: 26,
                            ),
                          ),

                          title: Text(
                            time,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.pinkAccent,
                            ),
                          ),

                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: Text(
                              "Sisa voucher: $stock",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),

                          trailing: null,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

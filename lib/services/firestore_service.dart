// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ====================================================
  // STREAM SOUVENIR
  // ====================================================
  Stream<QuerySnapshot<Map<String, dynamic>>> streamSouvenirs() {
    return _db.collection("souvenirs").snapshots();
  }

  // ====================================================
  // STREAM PHOTOBOX (MODEL A: MENGGUNAKAN STOCK)
  // ====================================================
  Stream<QuerySnapshot<Map<String, dynamic>>> streamPhotoboxSlots() {
    return _db.collection("photobox_slots").snapshots();
  }

  // ====================================================
  // REGISTER TAMU GABUNGAN
  // ====================================================
  Future<void> registerTamuGabungan({
    required String nama,
    required String alamat,
    required String email,
    required String telepon,
    required String hubungan,
    required String pesan,

    // souvenir
    required String? souvenirId,
    required String? souvenirName,

    // photobox
    required String? photoboxSlotId,
    required String? photoboxTime,
  }) async {
    try {
      final batch = _db.batch();

      // Buat dokumen tamu
      final tamuRef = _db.collection("tamu_kondangan").doc();

      batch.set(tamuRef, {
        "id": tamuRef.id,
        "nama": nama,
        "alamat": alamat,
        "email": email,
        "telepon": telepon,
        "hubungan": hubungan,
        "pesan": pesan,
        "souvenir_id": souvenirId,
        "souvenir_name": souvenirName,
        "photobox_slot_id": photoboxSlotId,
        "photobox_time": photoboxTime,
        "timestamp": FieldValue.serverTimestamp(),
      });

      // Update stok souvenir
      if (souvenirId != null && souvenirId.isNotEmpty) {
        final souvRef = _db.collection("souvenirs").doc(souvenirId);

        batch.update(souvRef, {
          "stock": FieldValue.increment(-1),
        });
      }

      // Update stok photobox (Model A)
      if (photoboxSlotId != null && photoboxSlotId.isNotEmpty) {
        final photoRef = _db.collection("photobox_slots").doc(photoboxSlotId);

        batch.update(photoRef, {
          "stock": FieldValue.increment(-1),
          "last_booked": tamuRef.id,
        });
      }

      // Commit semua
      await batch.commit();
    } catch (e) {
      // Biar ketahuan kalau Firestore DENIED atau punya error lain
      print("🔥 ERROR Firestore registerTamuGabungan: $e");
      rethrow;
    }
  }
}

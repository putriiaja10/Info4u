import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';

final guruProvider =
    StateNotifierProvider<
        GuruNotifier,
        AsyncValue<List<Map<String, dynamic>>>
    >((ref) => GuruNotifier());

class GuruNotifier
    extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  GuruNotifier() : super(const AsyncValue.loading()) {
    
  }

  final String defaultPassword = "admin123";

  Stream<List<DocumentSnapshot>> streamGuru() {
    return FirebaseFirestore.instance.collection("guru").snapshots().map((event) => event.docs);
  }

  Future<void> addGuru({
    required String nip,
    required String nama,
    required String mapel,
    required String email,
    required String noHp,
    required String fotoUrl,
  }) async {
    await FirebaseFirestore.instance.collection("guru").add({
      "nip": nip,
      "nama": nama,
      "mapel": mapel,
      "email": email,
      "noHp": noHp,
      "fotoUrl": fotoUrl,
    });
    
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: defaultPassword.trim(),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        return;
      }
      rethrow;
    }
  }

  Future<void> updateGuru({
    required String guruId,
    required String oldEmail,
    required String nip,
    required String nama,
    required String mapel,
    required String email,
    required String noHp,
    required String fotoUrl,
  }) async {
    await FirebaseFirestore.instance.collection("guru").doc(guruId).update({
      "nip": nip,
      "nama": nama,
      "mapel": mapel,
      "email": email,
      "noHp": noHp,
      "fotoUrl": fotoUrl,
    });
    
    if (email != oldEmail) {
    }
  }

  Future<void> deleteGuru(String id) async {
    await FirebaseFirestore.instance.collection("guru").doc(id).delete();
  }
}
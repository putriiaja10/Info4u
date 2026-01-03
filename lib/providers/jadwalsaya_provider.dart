import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/jadwal_model.dart';

final jadwalProviderNotifier = Provider<JadwalLogic>((ref) => JadwalLogic());

final jadwalStreamProvider = StreamProvider<List<JadwalModel>>((ref) {
  final logic = ref.watch(jadwalProviderNotifier);
  return FirebaseFirestore.instance
      .collection('jadwal_siswa')
      .where('uid', isEqualTo: logic.uid)
      .snapshots()
      .map((snapshot) =>
          snapshot.docs.map((doc) => JadwalModel.fromFirestore(doc)).toList());
});

class JadwalLogic {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser?.uid ?? '';

  int jamMasukMenit(String? jamStr) {
    if (jamStr == null || !jamStr.contains('.')) return 0;
    try {
      final parts = jamStr.split('.');
      return (int.parse(parts[0]) * 60) + int.parse(parts[1]);
    } catch (e) {
      return 0;
    }
  }

  Future<void> simpanJadwal({String? id, required Map<String, dynamic> data}) async {
    if (id == null) {
      await _firestore.collection('jadwal_siswa').add(data);
    } else {
      await _firestore.collection('jadwal_siswa').doc(id).update(data);
    }
  }

  Future<void> hapusJadwal(String id) async {
    await _firestore.collection('jadwal_siswa').doc(id).delete();
  }
}
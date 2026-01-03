import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final lombaProvider = StateNotifierProvider<LombaNotifier, List<DocumentSnapshot>>((ref) {
  return LombaNotifier();
});

class LombaNotifier extends StateNotifier<List<DocumentSnapshot>> {
  LombaNotifier() : super([]);

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<DocumentSnapshot>> streamLomba() {
    return _db
        .collection('lomba')
        .orderBy('tanggalDeadline', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }
}
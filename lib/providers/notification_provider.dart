import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationProvider = StreamProvider<Map<String, bool>>((ref) {
  final firestore = FirebaseFirestore.instance;

  Stream<bool> checkUpdate(String collection) {
    return firestore
        .collection(collection)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return false;
      final data = snap.docs.first.data();
      if (data['createdAt'] == null) return false;
      final DateTime date = (data['createdAt'] as Timestamp).toDate();
      return DateTime.now().difference(date).inHours < 24;
    });
  }

  final pStream = checkUpdate('pengumuman');
  final lStream = checkUpdate('lomba');
  final kStream = checkUpdate('kalender');

  return Stream.periodic(const Duration(seconds: 1)).asyncMap((_) async {
    final p = await pStream.first;
    final l = await lStream.first;
    final k = await kStream.first;
    return {
      'pengumuman': p,
      'lomba': l,
      'kalender': k,
      'any': p || l || k,
    };
  });
});
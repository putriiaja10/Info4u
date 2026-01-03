import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SppData {
  final String id;
  final String jurusan;
  final int biaya;
  final String deskripsi;
  final String detailInfo;

  SppData({
    required this.id,
    required this.jurusan,
    required this.biaya,
    required this.deskripsi,
    required this.detailInfo,
  });

  factory SppData.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return SppData(
      id: doc.id,
      jurusan: data['jurusan'] ?? '',
      biaya: data['biaya'] ?? 0,
      deskripsi: data['deskripsi'] ?? '',
      detailInfo: data['detailInfo'] ?? 'Tidak ada detail tambahan.',
    );
  }
}

final sppProvider = StreamProvider<List<SppData>>((ref) {
  return FirebaseFirestore.instance
      .collection('spp_biaya')
      .snapshots()
      .map((snapshot) =>
          snapshot.docs.map((doc) => SppData.fromFirestore(doc)).toList());
});
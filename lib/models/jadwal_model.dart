import 'package:cloud_firestore/cloud_firestore.dart';

class JadwalModel {
  final String id;
  final String uid;
  final String hari;
  final String tipe;
  final String? mapel;
  final String? namaEskul;
  final String jamMulai;
  final String jamSelesai;
  final String? kelas;
  final String? guru;

  JadwalModel({
    required this.id,
    required this.uid,
    required this.hari,
    required this.tipe,
    this.mapel,
    this.namaEskul,
    required this.jamMulai,
    required this.jamSelesai,
    this.kelas,
    this.guru,
  });

  factory JadwalModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return JadwalModel(
      id: doc.id,
      uid: data['uid'] ?? '',
      hari: data['hari'] ?? 'Senin',
      tipe: data['tipe'] ?? 'pelajaran',
      mapel: data['mapel'],
      namaEskul: data['nama'],
      jamMulai: data['jamMulai'] ?? '00.00',
      jamSelesai: data['jamSelesai'] ?? '00.00',
      kelas: data['kelas'],
      guru: data['guru'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'hari': hari,
      'tipe': tipe,
      'mapel': mapel,
      'nama': namaEskul,
      'jamMulai': jamMulai,
      'jamSelesai': jamSelesai,
      'kelas': kelas,
      'guru': guru,
    };
  }
}
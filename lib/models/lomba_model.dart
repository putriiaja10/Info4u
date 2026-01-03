import 'package:cloud_firestore/cloud_firestore.dart';

class LombaModel {
  final String id;
  final String judul;
  final String deskripsi;
  final String penyelenggara;
  final DateTime tanggalDeadline;
  final String kategori;
  final String linkPendaftaran;
  final String dibuatOleh;

  LombaModel({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.penyelenggara,
    required this.tanggalDeadline,
    required this.kategori,
    required this.linkPendaftaran,
    required this.dibuatOleh,
  });

  factory LombaModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return LombaModel(
      id: doc.id,
      judul: data['judul'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      penyelenggara: data['penyelenggara'] ?? '',
      tanggalDeadline: (data['tanggalDeadline'] as Timestamp).toDate(),
      kategori: data['kategori'] ?? 'Umum',
      linkPendaftaran: data['linkPendaftaran'] ?? '',
      dibuatOleh: data['dibuatOleh'] ?? 'Admin',
    );
  }
}
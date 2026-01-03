class BidangModel {
  final String id;
  final String nama;
  final String deskripsi;
  final String peluang;

  BidangModel({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.peluang,
  });

  factory BidangModel.fromFirestore(String id, Map<String, dynamic> data) {
    return BidangModel(
      id: id,
      nama: data['nama'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      peluang: data['peluang'] ?? '',
    );
  }
}
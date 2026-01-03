class SppModel {
  final String jurusan;
  final int biaya;
  final String detailInfo;

  SppModel({
    required this.jurusan,
    required this.biaya,
    required this.detailInfo,
  });

  factory SppModel.fromFirestore(Map<String, dynamic> data) {
    return SppModel(
      jurusan: data['jurusan'] ?? '-',
      biaya: data['biaya'] ?? 0,
      detailInfo: data['detailInfo'] ?? '-',
    );
  }
}
class SiswaModel {
  final String nama;
  final String nis;
  final String email;

  SiswaModel({required this.nama, required this.nis, required this.email});

  factory SiswaModel.fromFirestore(Map<String, dynamic> data) {
    return SiswaModel(
      nama: data['nama'] ?? 'Siswa',
      nis: data['nis'] ?? '-',
      email: data['email'] ?? '',
    );
  }

  factory SiswaModel.empty() {
    return SiswaModel(nama: 'Siswa', nis: '-', email: '');
  }
}

class EtikaModel {
  final String id;
  final String kategori;
  final List<String> poin;
  final int index;

  EtikaModel({
    required this.id,
    required this.kategori,
    required this.poin,
    required this.index,
  });

  factory EtikaModel.fromFirestore(Map<String, dynamic> data, String documentId) {
    return EtikaModel(
      id: documentId,
      kategori: data['kategori'] ?? '',
      poin: List<String>.from(data['poin'] ?? []),
      index: data['index'] ?? 0,
    );
  }
}
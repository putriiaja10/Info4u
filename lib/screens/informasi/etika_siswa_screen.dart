import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/etika_provider.dart';

class EtikaSiswaScreen extends ConsumerWidget {
  const EtikaSiswaScreen({super.key});

  static const Color navyDeep = Color(0xFF0A2647);
  static const Color electricBlue = Color(0xFF2C74B3);
  static const Color softBlueBg = Color(0xFFF5F8FF);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final etikaAsync = ref.watch(etikaProvider);

    return Scaffold(
      backgroundColor: softBlueBg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: navyDeep,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "TATA TERTIB SEKOLAH",
          style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 18),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            height: 25,
            decoration: const BoxDecoration(
              color: navyDeep,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          Expanded(
            child: etikaAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: electricBlue)),
              error: (err, _) => Center(child: Text("Error: $err")),
              data: (listEtika) => ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: listEtika.length,
                itemBuilder: (context, index) {
                  final item = listEtika[index];
                  return _buildCard(item.kategori, item.poin);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(String title, List<String> points) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: BoxDecoration(
              color: electricBlue.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: Row(
              children: [
                // Ikon gavel sudah dihapus dari sini
                Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800, 
                    color: navyDeep, 
                    fontSize: 15
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: points.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      width: 8, height: 8,
                      decoration: const BoxDecoration(color: electricBlue, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        p,
                        style: TextStyle(color: Colors.blueGrey.shade800, fontSize: 14, height: 1.6),
                      ),
                    ),
                  ],
                ),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
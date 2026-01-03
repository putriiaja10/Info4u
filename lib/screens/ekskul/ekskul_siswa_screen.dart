import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info4u/providers/ekskul_provider.dart';
import 'ekskul_siswa_detail_screen.dart';

class EkskulSiswaScreen extends ConsumerWidget {
  const EkskulSiswaScreen({super.key});

  static const Color navyDeep = Color(0xFF0A2647);
  static const Color electricBlue = Color(0xFF2C74B3);
  static const Color softBlueBg = Color(0xFFF5F8FF);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(ekskulProvider);

    return Scaffold(
      backgroundColor: softBlueBg,
      appBar: AppBar(
        elevation: 2,
        backgroundColor: navyDeep,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("EKSTRAKURIKULER",
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: Colors.white, fontSize: 18)),
        actions: const [SizedBox(width: 48)],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity, height: 20,
            decoration: const BoxDecoration(color: navyDeep, 
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30))),
          ),
          Expanded(
            child: data.when(
              loading: () => const Center(child: CircularProgressIndicator(color: electricBlue)),
              error: (e, _) => Center(child: Text("Error: $e")),
              data: (list) => list.isEmpty
                  ? const Center(child: Text("Belum ada ekskul yang terdaftar"))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      itemCount: list.length,
                      itemBuilder: (_, i) => _buildEkskulCard(context, list[i]),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEkskulCard(BuildContext context, dynamic item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EkskulSiswaDetailScreen(ekskulData: item))),
        borderRadius: BorderRadius.circular(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                  child: item["fotoUrl"] != null && item["fotoUrl"] != ""
                      ? Image.network(item["fotoUrl"], height: 180, width: double.infinity, fit: BoxFit.cover)
                      : Container(height: 180, width: double.infinity, color: Colors.grey[200], child: const Icon(Icons.image, size: 50, color: Colors.grey)),
                ),
                Positioned(
                  top: 15, right: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(12)),
                    child: Text(item["jadwal"] ?? '-', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item["namaEkskul"] ?? "Tanpa Nama",
                          style: const TextStyle(fontWeight: FontWeight.bold, color: navyDeep, fontSize: 18),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Pembina: ${item["pembina"] ?? '-'}",
                          style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_circle_right_rounded, color: electricBlue, size: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
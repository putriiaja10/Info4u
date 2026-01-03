import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info4u/providers/galeri_provider.dart';

class GaleriSiswaScreen extends ConsumerWidget {
  static const Color navyDeep = Color(0xFF0A2647);
  static const Color softBlueBg = Color(0xFFF8FAFF);
  static const Color accentBlue = Color(0xFF2C74B3);

  const GaleriSiswaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final galeri = ref.watch(galeriProvider);

    return Scaffold(
      backgroundColor: softBlueBg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: navyDeep,
        centerTitle: true,
        title: const Text(
          "Galeri Sekolah",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: galeri.when(
        loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2, color: accentBlue)),
        error: (e, _) => Center(child: Text("Error: $e", style: const TextStyle(color: Colors.grey))),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Text(
                "Belum ada data galeri",
                style: TextStyle(color: navyDeep.withOpacity(0.3)),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final item = list[i];

              return Container(
                margin: const EdgeInsets.only(bottom: 25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: navyDeep.withOpacity(0.04),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      child: Image.network(
                        item["fotoUrl"],
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 200,
                          color: Colors.grey[200],
                          child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: softBlueBg,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  item["kategori"]?.toString().toUpperCase() ?? "UMUM",
                                  style: const TextStyle(
                                    color: accentBlue,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                              Text(
                                item["tanggal"] ?? "-",
                                style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item["judul"] ?? "-",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: navyDeep,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
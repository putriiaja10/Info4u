import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info4u/providers/ekskul_provider.dart';
import 'ekskul_siswa_detail_screen.dart';

class EkskulSiswaScreen extends ConsumerWidget {
  const EkskulSiswaScreen({super.key});

  final Color primaryBlue = const Color(0xFF4A90E2);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(ekskulProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryBlue,
        title: const Text("Daftar Ekstrakurikuler", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Error: $e")),
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text("Belum ada ekskul yang terdaftar"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final item = list[i];

              return InkWell(
                onTap: () {
                  // Navigasi ke detail screen saat card diklik
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EkskulSiswaDetailScreen(ekskulData: item),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(15),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Gambar Ekskul yang lebih besar (180 tinggi)
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                        child: item["fotoUrl"] != null && item["fotoUrl"] != ""
                            ? Image.network(
                                item["fotoUrl"],
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                height: 180,
                                width: double.infinity,
                                color: Colors.grey[300],
                                child: const Center(child: Icon(Icons.image, size: 60, color: Colors.grey)),
                              ),
                      ),
                      ListTile(
                        title: Text(
                          item["namaEkskul"] ?? "Tanpa Nama",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "Pembina: ${item["pembina"] ?? '-'}\n"
                          "Jadwal: ${item["jadwal"] ?? '-'}\n"
                          "Deskripsi: ${item["deskripsi"]}",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        isThreeLine: true,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
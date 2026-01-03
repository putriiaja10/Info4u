import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/spp_provider.dart';

class SppSiswaScreen extends ConsumerWidget {
  const SppSiswaScreen({super.key});

  static const Color navyDeep = Color(0xFF0A2647);
  static const Color electricBlue = Color(0xFF2C74B3);
  static const Color softBlueBg = Color(0xFFF5F8FF);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sppAsync = ref.watch(sppProvider);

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
        title: const Text(
          "INFORMASI BIAYA SPP",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        actions: const [
          SizedBox(width: 48),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            height: 20,
            decoration: const BoxDecoration(
              color: navyDeep,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          Expanded(
            child: sppAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: electricBlue)),
              error: (err, stack) => Center(child: Text("Error: $err")),
              data: (daftarSpp) {
                if (daftarSpp.isEmpty) {
                  return const Center(child: Text("Data SPP tidak ditemukan"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: daftarSpp.length,
                  itemBuilder: (context, index) {
                    final item = daftarSpp[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item.jurusan,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: navyDeep,
                                    fontSize: 17,
                                  ),
                                ),
                              ),
                              Text(
                                "Rp ${item.biaya.toString().replaceAllMapped(RegExp(r'(\d{3})(?=\d)'), (Match m) => '${m[1]}.')}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: electricBlue,
                                  fontSize: 17,
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(color: Colors.black12, thickness: 1),
                          ),
                          Text(
                            item.deskripsi,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: navyDeep,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Rincian Biaya:",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.detailInfo,
                            style: TextStyle(
                              color: Colors.blueGrey.shade700,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
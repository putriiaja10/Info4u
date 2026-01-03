import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/lomba_provider.dart';
import 'lomba_siswa_detail.dart';

class LombaSiswaScreen extends ConsumerWidget {
  const LombaSiswaScreen({super.key});

  static const Color navyDeep = Color(0xFF0A2647);
  static const Color softBlueBg = Color(0xFFF5F8FF);
  static const Color accentBlue = Color(0xFF2C74B3);
  static const Color white = Colors.white;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: softBlueBg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: navyDeep,
        centerTitle: true,
        title: const Text(
          "Informasi Lomba",
          style: TextStyle(color: white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<List<DocumentSnapshot>>(
        stream: ref.read(lombaProvider.notifier).streamLomba(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: accentBlue));
          }

          final listLomba = snapshot.data ?? [];

          if (listLomba.isEmpty) {
            return const Center(child: Text("Belum ada info lomba"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: listLomba.length,
            itemBuilder: (context, index) {
              final data = listLomba[index].data() as Map<String, dynamic>;
              final DateTime deadline = (data["tanggalDeadline"] as Timestamp).toDate();

              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => LombaSiswaDetail(data: data)),
                ),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: navyDeep.withOpacity(0.04), blurRadius: 10)],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data["kategori"]?.toString().toUpperCase() ?? "UMUM",
                              style: const TextStyle(color: accentBlue, fontSize: 10, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              data["judul"] ?? "-",
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: navyDeep),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.calendar_month, size: 14, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(
                                  "Deadline: ${deadline.day}/${deadline.month}/${deadline.year}",
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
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
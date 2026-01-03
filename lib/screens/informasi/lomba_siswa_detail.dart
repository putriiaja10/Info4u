import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class LombaSiswaDetail extends StatelessWidget {
  final Map<String, dynamic> data;
  const LombaSiswaDetail({super.key, required this.data});

  static const Color navyDeep = Color(0xFF0A2647);
  static const Color white = Colors.white;

  @override
  Widget build(BuildContext context) {
    final DateTime deadline = (data["tanggalDeadline"] as Timestamp).toDate();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      appBar: AppBar(
        backgroundColor: navyDeep,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Detail Lomba", style: TextStyle(color: white, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data["judul"] ?? "-",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: navyDeep),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.business_center, size: 16, color: Color(0xFF2C74B3)),
                const SizedBox(width: 8),
                Text(data["penyelenggara"] ?? "-", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ],
            ),
            const Divider(height: 40),
            const Text("Deskripsi Lomba", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: navyDeep)),
            const SizedBox(height: 10),
            Text(
              data["deskripsi"] ?? "Tidak ada deskripsi.",
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.6),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.red.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.redAccent),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Batas Pendaftaran", style: TextStyle(fontSize: 12, color: Colors.redAccent)),
                      Text("${deadline.day}/${deadline.month}/${deadline.year}", 
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.redAccent)),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () async {
                  final String urlStr = data["linkPendaftaran"] ?? "";
                  if (urlStr.isEmpty) return;

                  final Uri url = Uri.parse(urlStr);
                  
                  try {
                    await launchUrl(
                      url,
                      mode: LaunchMode.externalApplication,
                    );
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Format link salah atau tidak bisa dibuka")),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2C74B3),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("DAFTAR SEKARANG", style: TextStyle(color: white, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Text("Diposting oleh: ${data["dibuatOleh"]}", style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
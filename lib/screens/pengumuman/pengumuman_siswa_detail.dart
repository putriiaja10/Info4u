import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PengumumanSiswaDetail extends StatelessWidget {
  final Map<String, dynamic> data;

  const PengumumanSiswaDetail({super.key, required this.data});

  static const Color navyDeep = Color(0xFF0A2647);
  static const Color softBlueBg = Color(0xFFF5F8FF);
  static const Color accentBlue = Color(0xFF2C74B3);
  static const Color white = Colors.white;

  @override
  Widget build(BuildContext context) {
    final DateTime date = (data["tanggal"] as Timestamp).toDate();
    final String formattedDate = "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";

    return Scaffold(
      backgroundColor: softBlueBg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: navyDeep,
        centerTitle: true,
        title: const Text(
          "Detail Pengumuman",
          style: TextStyle(color: white, fontWeight: FontWeight.w800, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Kontainer Utama (Card)
            Container(
              decoration: BoxDecoration(
                color: white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: navyDeep.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bagian Gambar
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    child: data["gambarUrl"] != null && data["gambarUrl"] != ""
                        ? Image.network(
                            data["gambarUrl"],
                            width: double.infinity,
                            height: 220,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            height: 150,
                            width: double.infinity,
                            color: navyDeep.withOpacity(0.1),
                            child: const Icon(Icons.notifications_active_outlined, size: 50, color: navyDeep),
                          ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tag Kategori & Tanggal
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: accentBlue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                data["kategori"]?.toString().toUpperCase() ?? "UMUM",
                                style: const TextStyle(color: accentBlue, fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                            ),
                            Text(
                              formattedDate,
                              style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),

                        // Judul
                        Text(
                          data["judul"] ?? "-",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: navyDeep,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Info Pembuat
                        Row(
                          children: [
                            const Icon(Icons.person_outline, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              "Oleh: ${data["dibuatOleh"] ?? "Admin"}",
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                            ),
                          ],
                        ),
                        
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 15),
                          child: Divider(thickness: 1),
                        ),

                        // Isi Deskripsi
                        const Text(
                          "Isi Pengumuman:",
                          style: TextStyle(fontWeight: FontWeight.bold, color: navyDeep),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          data["deskripsi"] ?? "-",
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.6,
                            color: Colors.blueGrey.shade800,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
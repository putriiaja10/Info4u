import 'package:flutter/material.dart';

class EkskulSiswaDetailScreen extends StatelessWidget {
  final Map<String, dynamic> ekskulData;

  const EkskulSiswaDetailScreen({super.key, required this.ekskulData});

  final Color primaryBlue = const Color(0xFF4A90E2);

  @override
  Widget build(BuildContext context) {
    String fotoUrl = ekskulData["fotoUrl"] ?? "";
    String namaEkskul = ekskulData["namaEkskul"] ?? "Detail Ekskul";
    String pembina = ekskulData["pembina"] ?? "-";
    String jadwal = ekskulData["jadwal"] ?? "-";
    String deskripsi = ekskulData["deskripsi"] ?? "Tidak ada deskripsi.";

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryBlue,
        leading: const BackButton(color: Colors.white),
        title: Text(
          namaEkskul,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: fotoUrl.isNotEmpty
                  ? Image.network(
                      fotoUrl,
                      height: 240,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 240,
                      width: double.infinity,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image, size: 80, color: Colors.grey),
                    ),
            ),
            const SizedBox(height: 20),

            // Title
            Text(
              namaEkskul,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),

            // Metadata (Pembina, Jadwal)
            Card(
              elevation: 0,
              color: primaryBlue.withOpacity(0.1),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.person_outline, size: 18, color: primaryBlue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text("Pembina: $pembina", style: TextStyle(color: primaryBlue, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 18, color: primaryBlue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text("Jadwal: $jadwal", style: TextStyle(color: primaryBlue, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // Description Title
            const Text(
              "Deskripsi Lengkap:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            // Full Description
            Text(
              deskripsi,
              style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
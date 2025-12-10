import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PengumumanSiswaDetail extends StatelessWidget {
  final Map<String, dynamic> data;

  const PengumumanSiswaDetail({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        leading: const BackButton(color: Colors.white),
        title: const Text(
          "Detail Pengumuman",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: data["gambarUrl"] != null && data["gambarUrl"] != ""
                ? Image.network(
                    data["gambarUrl"],
                    height: 240,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 240,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image, size: 80),
                  ),
          ),
          const SizedBox(height: 20),
          Text(
            data["judul"] ?? "-",
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              data["kategori"] ?? "-",
              style: const TextStyle(
                fontSize: 14,
                color: Colors.blue,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            data["deskripsi"] ?? "-",
            style: const TextStyle(fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 20),
          Text(
            "Diposting pada: ${(data["tanggal"] as Timestamp).toDate().toString().split(' ')[0]}",
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

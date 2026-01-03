import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class GuruJadwalScreen extends StatelessWidget {
  static const Color navyDeep = Color(0xFF0A2647);
  static const Color softBlueBg = Color(0xFFF8FAFF);
  static const Color accentBlue = Color(0xFF2C74B3);
  
  static const List<String> _hari = ["Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu"];

  const GuruJadwalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softBlueBg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: navyDeep,
        centerTitle: true,
        title: const Text(
          "Jadwal Mengajar",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('jadwal')
            .where('tipe', isEqualTo: 'pelajaran')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(strokeWidth: 2, color: accentBlue));
          }

          final allDocs = snapshot.data?.docs ?? [];
          if (allDocs.isEmpty) {
            return const Center(child: Text("Belum ada jadwal tersedia"));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
            itemCount: _hari.length,
            itemBuilder: (context, index) {
              final hariIni = _hari[index];
              final jadwalPerHari = allDocs.where((doc) => doc['hari'] == hariIni).toList();

              if (jadwalPerHari.isEmpty) return const SizedBox.shrink();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 25, top: 15),
                    child: Text(
                      hariIni.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: navyDeep,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                  ...jadwalPerHari.map((item) {
                    final data = item.data() as Map<String, dynamic>;
                    final isLastInGroup = jadwalPerHari.indexOf(item) == jadwalPerHari.length - 1;
                    return _buildTimelineItem(data, isLastInGroup);
                  }).toList(),
                  const SizedBox(height: 10),
                  const Divider(height: 40, thickness: 1, color: Color(0xFFEEEEEE)),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTimelineItem(Map<String, dynamic> data, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 55,
            child: Text(
              data['jamMulai'] ?? "--",
              style: const TextStyle(
                color: accentBlue,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          Column(
            children: [
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(top: 4),
                decoration: const BoxDecoration(color: accentBlue, shape: BoxShape.circle),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: accentBlue.withOpacity(0.15),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['mapel'] ?? "MAPEL",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: navyDeep,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "${data['guru']}  •  ${data['kelas']}",
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
                const SizedBox(height: 25), 
              ],
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/administrator_provider.dart';

class GuruSiswaScreen extends ConsumerWidget {
  const GuruSiswaScreen({super.key});

  static const Color navyDeep = Color(0xFF0A2647);
  static const Color softBlueBg = Color(0xFFF5F8FF);
  static const Color accentBlue = Color(0xFF2C74B3);
  static const Color white = Colors.white;

  void showProfileDetail(BuildContext context, Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.grey[200],
              backgroundImage: data["fotoUrl"] != ""
                  ? NetworkImage(data["fotoUrl"])
                  : null,
              child: data["fotoUrl"] == ""
                  ? const Icon(Icons.person, size: 50, color: Colors.grey)
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              data["nama"] ?? "-",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: navyDeep,
              ),
            ),
            Text(
              data["mapel"] ?? "Guru Mata Pelajaran",
              style: const TextStyle(
                fontSize: 16,
                color: accentBlue,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Divider(),
            ),
            _infoTile(Icons.badge_outlined, "NIP", data["nip"]),
            _infoTile(Icons.alternate_email_rounded, "Email", data["email"]),
            _infoTile(
              Icons.phone_android_rounded,
              "No. Handphone",
              data["noHp"],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: softBlueBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: accentBlue),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                value?.toString() ?? "-",
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: navyDeep,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: softBlueBg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: navyDeep,
        centerTitle: true,
        title: const Text(
          "DATA GURU",
          style: TextStyle(
            color: white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<List<DocumentSnapshot>>(
        stream: ref.read(guruProvider.notifier).streamGuru(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: accentBlue),
            );
          }

          final listGuru = snapshot.data ?? [];
          if (listGuru.isEmpty)
            return const Center(child: Text("Belum ada data guru"));

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: listGuru.length,
            itemBuilder: (context, index) {
              final data =
                  listGuru[index].data() as Map<String, dynamic>? ?? {};

              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: navyDeep.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: softBlueBg,
                    backgroundImage: data["fotoUrl"] != ""
                        ? NetworkImage(data["fotoUrl"])
                        : null,
                    child: data["fotoUrl"] == ""
                        ? const Icon(Icons.person, color: accentBlue)
                        : null,
                  ),
                  title: Text(
                    data["nama"] ?? "-",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: navyDeep,
                    ),
                  ),
                  subtitle: Text(
                    data["mapel"] ?? "Guru",
                    style: const TextStyle(fontSize: 13),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: Colors.grey,
                  ),
                  onTap: () => showProfileDetail(context, data),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

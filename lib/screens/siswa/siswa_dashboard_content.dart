import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info4u/screens/kalender/event_sekolah_screen.dart';
import '../../providers/siswa_profile_provider.dart';
import 'pengumuman_siswa_screen.dart';
import '../ekskul/ekskul_siswa_screen.dart';
import '../galeri/galeri_siswa_screen.dart';

class SiswaDashboardContent extends ConsumerWidget {
  const SiswaDashboardContent({super.key});

  final Color softBlue = const Color(0xFF4A90E2);
  final Color softBlueLight = const Color(0xFFE8F2FF);
  final Color orangeAccent = const Color(0xFFFB8C00);
  final Color greenAccent = const Color(0xFF43A047);
  final Color pinkAccent = const Color(0xFFD81B60);
  final Color tealAccent = const Color(0xFF00ACC1);

  Widget quickCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(.4)),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 34, color: color),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            )
          ],
        ),
      ),
    );
  }

  void showNotificationPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Notifikasi Baru'),
        content: const Column(
         mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• Tugas Matematika dikirim hari ini.'),
            SizedBox(height: 8),
            Text('• Event lomba antar kelas dibuka!'),
            SizedBox(height: 8),
            Text('• Ada pengumuman baru dari kesiswaan.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final siswaDataAsync = ref.watch(siswaProfileProvider);
    String nama = "Siswa";

    siswaDataAsync.when(
      data: (data) {
        nama = data["nama"] ?? "Siswa";
      },
      loading: () {},
      error: (e, s) {},
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [softBlue, const Color(0xFF6FB7FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: softBlue.withOpacity(.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            
            child: Column( 
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text( 
                  "Info4u",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8), 
                Text(
                  "Hai, $nama 👋", 
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Akses Cepat",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 1.15,
            children: [
              quickCard(
                icon: Icons.campaign,
                title: "Pengumuman Baru",
                color: orangeAccent,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PengumumanSiswaScreen(),
                    ),
                  );
                },
              ),
              quickCard(
                icon: Icons.event,
                title: "Event Sekolah",
                color: greenAccent,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const KegiatanSekolahScreen(), 
                    ),
                  );
                },
              ),
              quickCard(
                icon: Icons.photo_library,
                title: "Galeri Sekolah",
                color: pinkAccent,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const GaleriSiswaScreen(),
                    ),
                  );
                },
              ),
              quickCard(
                icon: Icons.sports_soccer,
                title: "Ekstrakurikuler",
                color: tealAccent,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EkskulSiswaScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
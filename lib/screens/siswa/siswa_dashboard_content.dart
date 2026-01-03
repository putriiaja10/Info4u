import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info4u/screens/ekskul/ekskul_siswa_screen.dart';
import 'package:info4u/screens/galeri/galeri_siswa_screen.dart';
import 'package:info4u/screens/guru/guru_screen.dart';
import 'package:info4u/screens/guru/tampilan_siswa_guru.dart';
import 'package:info4u/screens/jadwal/jadwal_saya_siswa_screen.dart';
import 'package:info4u/screens/jadwal/jadwal_screen.dart';
import 'package:info4u/screens/jadwal/tampilan_siswa_jadwal.dart';
import 'package:info4u/screens/kalender/event_sekolah_screen.dart';
import 'package:info4u/screens/pengumuman/pengumuman_siswa_screen.dart';
import 'package:info4u/screens/informasi/bidang_siswa_screen.dart';
import 'package:info4u/screens/informasi/etika_siswa_screen.dart';
import 'package:info4u/screens/informasi/lomba_siswa_screen.dart';
import 'package:info4u/screens/informasi/spp_siswa_screen.dart';
import '../../providers/siswa_profile_provider.dart';

class SiswaDashboardContent extends ConsumerStatefulWidget {
  const SiswaDashboardContent({super.key});

  @override
  ConsumerState<SiswaDashboardContent> createState() =>
      _SiswaDashboardContentState();
}

class _SiswaDashboardContentState extends ConsumerState<SiswaDashboardContent> {
  late PageController _pageController;
  int _currentBannerIndex = 0;
  Timer? _timer;

  static const Color navyDeep = Color(0xFF0A2647);
  static const Color electricBlue = Color(0xFF2C74B3);
  static const Color accentBlue = Color(0xFF0A4D68);

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _timer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
      if (_pageController.hasClients) {
        _currentBannerIndex = (_currentBannerIndex + 1) % 3;
        _pageController.animateToPage(
          _currentBannerIndex,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 17) return 'Selamat Siang';
    return 'Selamat Malam';
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(siswaProfileProvider);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          profile.when(
            data: (data) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getGreeting(),
                  style: TextStyle(
                    color: Colors.blueGrey.shade400,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  data.nama,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: navyDeep,
                  ),
                ),
              ],
            ),
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const SizedBox(),
          ),
          const SizedBox(height: 25),
          Container(
            height: 170,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                colors: [electricBlue, accentBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  top: -20,
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.white.withOpacity(0.05),
                  ),
                ),
                PageView(
                  controller: _pageController,
                  onPageChanged: (index) =>
                      setState(() => _currentBannerIndex = index),
                  children: [
                    _buildBannerContent(
                      "Motivasi Hari Ini",
                      "Masa depan adalah milik\nmereka yang percaya.",
                      "Teruslah belajar dan berproses setiap hari.",
                    ),
                    _buildBannerContent(
                      "Tips Belajar",
                      "Istirahat sejenak bukan berarti\nkamu menyerah.",
                      "Kesehatan mentalmu sama pentingnya dengan nilai.",
                    ),
                    _buildBannerContent(
                      "Semangat",
                      "Jangan bandingkan prosesmu\ndengan orang lain.",
                      "Setiap bunga mekar pada waktunya sendiri.",
                    ),
                  ],
                ),
                Positioned(
                  bottom: 15,
                  left: 24,
                  child: Row(
                    children: List.generate(
                      3,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 5),
                        height: 6,
                        width: _currentBannerIndex == index ? 18 : 6,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(
                            _currentBannerIndex == index ? 1 : 0.4,
                          ),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              _buildModernStat(
                context,
                "Pengumuman",
                Icons.notifications_rounded,
                const Color(0xFFD32F2F),
                const PengumumanSiswaScreen(),
              ),
              const SizedBox(width: 15),
              _buildModernStat(
                context,
                "Kalender",
                Icons.event_note_rounded,
                const Color(0xFF2E7D32),
                const EventSekolahScreen(),
              ),
              const SizedBox(width: 15),
              _buildModernStat(
                context,
                "SPP",
                Icons.account_balance_wallet_rounded,
                const Color(0xFF6A1B9A),
                const SppSiswaScreen(),
              ),
            ],
          ),
          const SizedBox(height: 35),
          const Text(
            "Layanan Siswa",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: navyDeep,
            ),
          ),
          const SizedBox(height: 15),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            mainAxisSpacing: 25,
            crossAxisSpacing: 10,
            children: [
              _buildIconMenu(
                context,
                Icons.emoji_events_rounded,
                "Lomba",
                const Color(0xFFFF9800),
                const LombaSiswaScreen(),
              ),
              _buildIconMenu(
                context,
                Icons.people_alt_rounded,
                "Guru",
                electricBlue,
                const GuruSiswaScreen(),
              ),
              _buildIconMenu(
                context,
                Icons.schedule_rounded,
                "Jadwal",
                const Color(0xFF009688),
                const JadwalGuru(),
              ),
              _buildIconMenu(
                context,
                Icons.sports_soccer_rounded,
                "Ekskul",
                const Color(0xFF4CAF50),
                const EkskulSiswaScreen(),
              ),
              _buildIconMenu(
                context,
                Icons.collections_bookmark_rounded,
                "Etika",
                const Color(0xFF3F51B5),
                const EtikaSiswaScreen(),
              ),
              _buildIconMenu(
                context,
                Icons.workspaces_rounded,
                "Bidang",
                const Color(0xFF9C27B0),
                const BidangSiswaScreen(),
              ),
              _buildIconMenu(
                context,
                Icons.photo_library_rounded,
                "Galeri",
                const Color.fromARGB(255, 19, 149, 205),
                const GaleriSiswaScreen(),
              ),
            ],
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildBannerContent(String tag, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              tag,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernStat(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    Widget target,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => target),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 10),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconMenu(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    Widget target,
  ) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => target),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: navyDeep,
            ),
          ),
        ],
      ),
    );
  }
}

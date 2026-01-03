import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info4u/models/search_item_model.dart';
import 'package:info4u/providers/search_provider.dart';
import 'package:info4u/providers/notification_provider.dart';
import 'package:info4u/screens/informasi/lomba_siswa_screen.dart';
import 'package:info4u/screens/kalender/event_sekolah_screen.dart';
import 'package:info4u/screens/pengumuman/pengumuman_siswa_screen.dart';
import 'package:info4u/screens/informasi/lomba_siswa_screen.dart';
import 'package:info4u/screens/siswa/siswa_dashboard_content.dart';
import 'package:info4u/screens/profile/siswa_profile_page.dart';
import 'package:info4u/screens/siswa/ai_screen.dart';
import 'package:info4u/screens/informasi/spp_siswa_screen.dart';
import '../jadwal/jadwal_saya_siswa_screen.dart';
import '../guru/guru_screen.dart';
import '../jadwal/jadwal_screen.dart';
import '../ekskul/ekskul_siswa_screen.dart';

class SiswaManagementScreen extends ConsumerStatefulWidget {
  const SiswaManagementScreen({super.key});

  @override
  ConsumerState<SiswaManagementScreen> createState() =>
      _SiswaManagementScreenState();
}

class _SiswaManagementScreenState extends ConsumerState<SiswaManagementScreen> {
  int _selectedIndex = 0;
  bool _isSearching = false;
  late TextEditingController _searchController;
  late FocusNode _searchFocusNode;

  static const Color navyDeep = Color(0xFF0A2647);
  static const Color softBlueBg = Color(0xFFF5F8FF);
  static const Color accentBlue = Color(0xFF2C74B3);

  final List<Widget> _pages = [
    const SiswaDashboardContent(),
    const JadwalSayaSiswaScreen(),
    const AiScreen(),
    const SiswaProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _startSearch() {
    setState(() => _isSearching = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });
  }

  void _navigateToFeature(String route) {
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });

    switch (route) {
      case 'pengumuman':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PengumumanSiswaScreen()),
        );
        break;
      case 'kalender':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EventSekolahScreen()),
        );
        break;
      case 'spp':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SppSiswaScreen()),
        );
        break;
      case 'guru':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const GuruScreen()),
        );
        break;
      case 'jadwal':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const JadwalScreen()),
        );
        break;
      case 'ekskul':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EkskulSiswaScreen()),
        );
        break;
      case 'ai':
        setState(() => _selectedIndex = 2);
        break;
      case 'profil':
        setState(() => _selectedIndex = 3);
        break;
    }
  }

  // FUNGSI UNTUK ITEM POPUP (DROPDOWN)
  PopupMenuItem<int> _buildPopupItem(
    int value,
    String title,
    IconData icon,
    Color color,
    bool isNew,
  ) {
    return PopupMenuItem<int>(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isNew ? FontWeight.bold : FontWeight.normal,
              color: navyDeep,
            ),
          ),
          const Spacer(),
          if (isNew)
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.redAccent,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildAppBarActions() {
    if (_isSearching) return [];

    final notifAsync = ref.watch(notificationProvider);
    final hasUpdate = notifAsync.value?['any'] ?? false;
    final status = notifAsync.value;

    return [
      IconButton(
        icon: const Icon(Icons.search, color: Colors.white),
        onPressed: _startSearch,
      ),
      PopupMenuButton<int>(
        offset: const Offset(0, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        icon: Stack(
          alignment: Alignment.center,
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white24,
              child: Icon(Icons.notifications, color: Colors.white, size: 20),
            ),
            if (hasUpdate)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                    border: Border.all(color: navyDeep, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
        onSelected: (value) {
          if (value == 1)
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PengumumanSiswaScreen()),
            );
          if (value == 2)
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LombaSiswaScreen()),
            );
          if (value == 3)
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EventSekolahScreen()),
            );
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            enabled: false,
            child: Text(
              "INFORMASI TERBARU",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: navyDeep.withOpacity(0.5),
              ),
            ),
          ),
          const PopupMenuDivider(),
          _buildPopupItem(
            1,
            "Pengumuman",
            Icons.campaign_rounded,
            Colors.red,
            status?['pengumuman'] ?? false,
          ),
          _buildPopupItem(
            2,
            "Info Lomba",
            Icons.emoji_events_rounded,
            Colors.orange,
            status?['lomba'] ?? false,
          ),
          _buildPopupItem(
            3,
            "Kalender",
            Icons.event_available_rounded,
            Colors.green,
            status?['kalender'] ?? false,
          ),
        ],
      ),
      const SizedBox(width: 10),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softBlueBg,
      appBar: (_selectedIndex == 0)
          ? AppBar(
              elevation: 2,
              backgroundColor: navyDeep,
              title: _isSearching
                  ? TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'Cari fitur...',
                        hintStyle: TextStyle(color: Colors.white70),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (v) => _navigateToFeature(v),
                    )
                  : const Text(
                      "INFO4U",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
              leading: _isSearching
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: _stopSearch,
                    )
                  : null,
              actions: _buildAppBarActions(),
            )
          : null,
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (i) => setState(() => _selectedIndex = i),
      type: BottomNavigationBarType.fixed,
      selectedItemColor: accentBlue,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_rounded),
          label: 'Beranda',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.assignment_rounded),
          label: 'Jadwal',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.auto_awesome_rounded),
          label: 'AI',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_pin_rounded),
          label: 'Profil',
        ),
      ],
    );
  }
}

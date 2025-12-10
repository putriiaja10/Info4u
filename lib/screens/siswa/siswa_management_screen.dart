import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info4u/providers/siswa_profile_provider.dart';
import 'package:info4u/screens/auth/login_screen.dart';
import 'siswa_dashboard_content.dart';
import 'siswa_update_profile_screen.dart';
import 'siswa_update_password_screen.dart';
import 'jadwal_saya_siswa_screen.dart';

class SiswaManagementScreen extends ConsumerWidget {
  const SiswaManagementScreen({super.key});

  final Color primaryBlue = const Color(0xFF4A90E2);

  void _logout(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final siswaDataAsync = ref.watch(siswaProfileProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryBlue,
        title: const Text(
          "Dashboard Siswa",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications, color: Colors.white),
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            siswaDataAsync.when(
              loading: () => DrawerHeader(
                decoration: BoxDecoration(color: primaryBlue),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
              error: (e, stack) => DrawerHeader(
                decoration: BoxDecoration(color: primaryBlue),
                child: const Text("Error loading profile", style: TextStyle(color: Colors.white)),
              ),
              data: (siswaData) {
                final nama = siswaData["nama"] ?? "Siswa";
                final nis = siswaData["nis"] ?? "-";

                return UserAccountsDrawerHeader(
                  decoration: BoxDecoration(color: primaryBlue),
                  accountName: Text(
                    nama,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  accountEmail: Text(
                    "NIS: $nis",
                    style: const TextStyle(fontSize: 14),
                  ),
                  currentAccountPicture: const CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: Colors.blue),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text("Dashboard"),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text("Jadwal Saya"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const JadwalSayaSiswaScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Ubah Profil'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SiswaUpdateProfileScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: const Text('Ubah Kata Sandi'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SiswaUpdatePasswordScreen(),
                  ),
                );
              },
            ),
            const Divider(),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: () {
                _logout(context);
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      body: const SiswaDashboardContent(),
    );
  }
}

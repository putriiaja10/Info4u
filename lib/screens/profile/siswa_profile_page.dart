import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../providers/siswa_profile_provider.dart';
import '../auth/login_screen.dart';
import 'siswa_update_profile_screen.dart';
import 'siswa_update_password_screen.dart';

class SiswaProfilePage extends ConsumerWidget {
  const SiswaProfilePage({super.key});

  static const Color navyDeep = Color(0xFF0A2647);
  static const Color softBlueBg = Color(0xFFF5F8FF);
  static const Color electricBlue = Color(0xFF2C74B3);
  static const Color accentBlue = Color(0xFF0A4D68);

  void _logout(BuildContext context, WidgetRef ref) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: softBlueBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Konfirmasi Keluar",
            style: TextStyle(color: navyDeep, fontWeight: FontWeight.w700)),
        content: const Text("Apakah Anda yakin ingin keluar dari aplikasi?",
            style: TextStyle(color: Colors.grey)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              ref.invalidate(siswaProfileProvider);
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Keluar"),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: softBlueBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.help_outline_rounded, color: electricBlue),
            SizedBox(width: 10),
            Text("Pusat Bantuan",
                style: TextStyle(color: navyDeep, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Kontak Bantuan:",
                style: TextStyle(color: navyDeep, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            _helpContactItem("Email", "admin@sekolah.sch.id", Icons.email_rounded),
            const SizedBox(height: 8),
            _helpContactItem("Telepon", "(021) 1234-5678", Icons.phone_rounded),
            const SizedBox(height: 8),
            _helpContactItem("Jam Operasi", "Senin-Jumat, 08:00-16:00", Icons.access_time_rounded),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: electricBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "Silakan hubungi admin untuk bantuan terkait aplikasi.",
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Tutup")),
        ],
      ),
    );
  }

  Widget _helpContactItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: electricBlue),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              Text(value, style: const TextStyle(color: navyDeep, fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(siswaProfileProvider);

    return Scaffold(
      backgroundColor: softBlueBg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [electricBlue, accentBlue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -30, top: -30,
                      child: CircleAvatar(radius: 90, backgroundColor: Colors.white.withOpacity(0.05)),
                    ),
                    Positioned(
                      left: -20, bottom: 40,
                      child: CircleAvatar(radius: 60, backgroundColor: Colors.white.withOpacity(0.03)),
                    ),
                    Center(
                      child: profile.when(
                        data: (data) => Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [Colors.white.withOpacity(0.8), Colors.white.withOpacity(0.2)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: const CircleAvatar(
                                radius: 48,
                                backgroundColor: Colors.white,
                                child: Icon(Icons.person_rounded, size: 52, color: accentBlue),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Text(
                                data.nama,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "NIS: ${data.nis}",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
                        error: (_, __) => const SizedBox(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: navyDeep.withOpacity(0.08),
                          blurRadius: 15,
                          spreadRadius: 1,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildMenuItem(
                          icon: Icons.person_outline_rounded,
                          title: "Ubah Profil",
                          subtitle: "Perbarui data diri Anda",
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SiswaUpdateProfileScreen()),
                          ),
                        ),
                        _buildDivider(),
                        _buildMenuItem(
                          icon: Icons.lock_reset_rounded,
                          title: "Ubah Kata Sandi",
                          subtitle: "Ganti kata sandi untuk keamanan",
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SiswaUpdatePasswordScreen()),
                          ),
                        ),
                        _buildDivider(),
                        _buildMenuItem(
                          icon: Icons.help_outline_rounded,
                          title: "Pusat Bantuan",
                          subtitle: "Butuh bantuan? Hubungi admin",
                          onTap: () => _showHelpDialog(context),
                        ),
                        _buildDivider(),
                        _buildMenuItem(
                          icon: Icons.logout_rounded,
                          title: "Keluar Aplikasi",
                          subtitle: "Akhiri sesi Anda",
                          onTap: () => _logout(context, ref),
                          isDestructive: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDestructive ? Colors.red.withOpacity(0.1) : electricBlue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: isDestructive ? Colors.red : electricBlue, size: 22),
      ),
      title: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isDestructive ? Colors.red : navyDeep)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
      trailing: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
        child: Icon(Icons.chevron_right_rounded, color: Colors.grey.shade500, size: 22),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Divider(height: 1, thickness: 0.5, color: Colors.grey.shade200),
    );
  }
}
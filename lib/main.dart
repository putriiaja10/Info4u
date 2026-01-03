import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:info4u/screens/auth/login_screen.dart';
import 'package:info4u/screens/auth/splash_screen.dart'; 
import 'package:info4u/screens/ekskul/ekskul_screen.dart';
import 'package:info4u/screens/galeri/galeri_screen.dart';
import 'package:info4u/screens/guru/tampilan_siswa_guru.dart';
import 'package:info4u/screens/jadwal/jadwal_screen.dart';
import 'package:info4u/screens/kalender/event_sekolah_screen.dart';
import 'package:info4u/screens/kalender/kalender_screen.dart';
import 'package:info4u/screens/pengumuman/pengumuman_screen.dart';
import 'package:info4u/screens/siswa/ai_screen.dart';
import 'package:info4u/screens/informasi/bidang_siswa_screen.dart';
import 'package:info4u/screens/informasi/etika_siswa_screen.dart';
import 'package:info4u/screens/informasi/lomba_siswa_screen.dart';
import 'package:info4u/screens/admin_siswa/siswa_screen.dart';
import 'package:info4u/screens/siswa/siswa_management_screen.dart';
import 'package:info4u/screens/ekskul/ekskul_siswa_screen.dart';
import 'package:info4u/screens/galeri/galeri_siswa_screen.dart';
import 'firebase_options.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guru/guru_screen.dart';
import 'providers/jadwalsaya_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await dotenv.load(fileName: ".env");
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(), 
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/home-siswa': (context) => const SiswaManagementScreen(), 
        '/guru': (context) => const GuruScreen(),
        '/siswa': (context) => SiswaScreen(),
        '/pengumuman': (context) => const PengumumanScreen(),
        '/jadwal': (context) => const JadwalScreen(),
        '/kalender': (context) => const KalenderScreen(),
        '/kegiatan-sekolah': (context) => const EventSekolahScreen(),
        '/ekskul-siswa': (context) => const EkskulSiswaScreen(),
        '/galeri-siswa': (context) => const GaleriSiswaScreen(),
        '/ekskul-admin': (context) => const EkskulScreen(),
        '/chatbot': (context) => const AiScreen(),
        '/galeri-admin': (context) => const GaleriScreen(),
        '/etika': (context) => const EtikaSiswaScreen(),
         '/bidang': (context) => const BidangSiswaScreen(),
         '/lomba': (context) => const LombaSiswaScreen(),
         '/gurusiswa': (context) => const GuruSiswaScreen(),
      },
    );
  }
}
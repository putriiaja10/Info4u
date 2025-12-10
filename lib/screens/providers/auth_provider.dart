import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController();
});

class AuthController {
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return 'User tidak ditemukan';
      } else if (e.code == 'wrong-password') {
        return 'Password salah';
      } else if (e.code == 'invalid-email') {
        return 'Email tidak valid';
      } else if (e.code == 'user-disabled') {
        return 'User dinonaktifkan';
      } else if (e.code == 'too-many-requests') {
        return 'Terlalu banyak percobaan. Coba lagi nanti';
      } else {
        return 'Login gagal: ${e.message}';
      }
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    }
  }

  // Method untuk menentukan role berdasarkan email
  String getUserRole(String email) {
    if (email.contains("@admin") || 
        email == "admin@sekolah.com" || 
        email == "admin@gmail.com" ||
        email.endsWith("@admin.com")) {
      return "admin";
    } else {
      return "siswa";
    }
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  User? get currentUser => FirebaseAuth.instance.currentUser;

  Stream<User?> get authStateChanges => FirebaseAuth.instance.authStateChanges();
}
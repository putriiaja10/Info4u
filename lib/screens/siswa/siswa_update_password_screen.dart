import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SiswaUpdatePasswordScreen extends StatefulWidget {
  const SiswaUpdatePasswordScreen({super.key});

  @override
  State<SiswaUpdatePasswordScreen> createState() => _SiswaUpdatePasswordScreenState();
}

class _SiswaUpdatePasswordScreenState extends State<SiswaUpdatePasswordScreen> {
  final TextEditingController oldPassC = TextEditingController();
  final TextEditingController newPassC = TextEditingController();

  bool isLoading = false;
  bool showOld = false;
  bool showNew = false;

  Future<void> updatePassword() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage("User tidak ditemukan. Silakan login ulang.");
      return;
    }
    if (oldPassC.text.isEmpty || newPassC.text.isEmpty) {
      _showMessage("Semua field harus diisi.");
      return;
    }
    setState(() => isLoading = true);
    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: oldPassC.text,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassC.text);
      _showMessage("Password berhasil diperbarui!");
      oldPassC.clear();
      newPassC.clear();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        _showMessage("Password lama salah.");
      } else {
        _showMessage("Gagal memperbarui password: ${e.message}");
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ubah Kata Sandi"),
        backgroundColor: const Color(0xFF4A90E2),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: oldPassC,
              obscureText: !showOld,
              decoration: InputDecoration(
                labelText: 'Password Lama',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(showOld ? Icons.visibility : Icons.visibility_off),
                  onPressed: () {
                    setState(() {
                      showOld = !showOld;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: newPassC,
              obscureText: !showNew,
              decoration: InputDecoration(
                labelText: 'Password Baru',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(showNew ? Icons.visibility : Icons.visibility_off),
                  onPressed: () {
                    setState(() {
                      showNew = !showNew;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : updatePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A90E2),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Perbarui Password",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

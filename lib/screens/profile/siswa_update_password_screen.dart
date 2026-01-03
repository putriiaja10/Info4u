import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SiswaUpdatePasswordScreen extends StatefulWidget {
  const SiswaUpdatePasswordScreen({super.key});

  @override
  State<SiswaUpdatePasswordScreen> createState() =>
      _SiswaUpdatePasswordScreenState();
}

class _SiswaUpdatePasswordScreenState
    extends State<SiswaUpdatePasswordScreen> {
  final TextEditingController oldPassC = TextEditingController();
  final TextEditingController newPassC = TextEditingController();

  bool isLoading = false;
  bool showOld = false;
  bool showNew = false;

  // Variabel warna tema INFO4U
  static const Color navyDeep = Color(0xFF0A2647);
  static const Color electricBlue = Color(0xFF2C74B3);
  static const Color softBlueBg = Color(0xFFF5F8FF);

  Future<void> updatePassword() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('User tidak ditemukan. Silakan login ulang.');
      return;
    }
    if (oldPassC.text.isEmpty || newPassC.text.isEmpty) {
      _showMessage('Semua field harus diisi.');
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

      _showMessage('Password berhasil diperbarui');
      oldPassC.clear();
      newPassC.clear();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        _showMessage('Password lama salah');
      } else {
        _showMessage(e.message ?? 'Gagal memperbarui password');
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: navyDeep, // Menyesuaikan warna SnackBar
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  InputDecoration _decoration(String label, bool visible, VoidCallback toggle) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: navyDeep.withOpacity(0.7)),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: electricBlue, width: 1.5),
      ),
      suffixIcon: IconButton(
        icon: Icon(
          visible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
          color: electricBlue, // Warna icon mata
        ),
        onPressed: toggle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softBlueBg, // Warna background baru
      appBar: AppBar(
        elevation: 0,
        backgroundColor: navyDeep, // Warna AppBar baru
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'UBAH PASSWORD',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              TextField(
                controller: oldPassC,
                obscureText: !showOld,
                decoration: _decoration(
                  'Password Lama',
                  showOld,
                  () => setState(() => showOld = !showOld),
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: newPassC,
                obscureText: !showNew,
                decoration: _decoration(
                  'Password Baru',
                  showNew,
                  () => setState(() => showNew = !showNew),
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: electricBlue, // Warna tombol baru
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: isLoading ? null : updatePassword,
                  child: isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'SIMPAN PASSWORD',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
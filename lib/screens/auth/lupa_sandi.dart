import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info4u/providers/auth_provider.dart';

class LupaSandiScreen extends ConsumerStatefulWidget {
  const LupaSandiScreen({super.key});

  @override
  ConsumerState<LupaSandiScreen> createState() => _LupaSandiScreenState();
}

class _LupaSandiScreenState extends ConsumerState<LupaSandiScreen> {
  final emailController = TextEditingController();
  bool _isLoading = false;

  // Warna disesuaikan dengan tema Dashboard
  static const Color navyDeep = Color(0xFF0A2647);
  static const Color electricBlue = Color(0xFF2C74B3);
  static const Color accentBlue = Color(0xFF0A4D68);
  static const Color softBlueBg = Color(0xFFF5F8FF);

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: isError ? Colors.redAccent : electricBlue,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Future<void> _handleResetPassword() async {
    if (emailController.text.isEmpty) {
      _showSnackBar('Masukkan email Anda', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final error = await ref
        .read(authControllerProvider)
        .resetPassword(email: emailController.text.trim());

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error == null) {
      _showSnackBar('Link reset telah dikirim ke email Anda', isError: false);
      Navigator.pop(context);
    } else {
      _showSnackBar(error, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softBlueBg,
      body: Stack(
        children: [
          // Dekorasi Lingkaran Atas
          Positioned(
            top: -50,
            right: -50,
            child: CircleAvatar(
              radius: 100,
              backgroundColor: electricBlue.withOpacity(0.05),
            ),
          ),
          
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 10, top: 10),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: navyDeep),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 40),
                        const Text(
                          "Pulihkan\nKata Sandi",
                          style: TextStyle(
                            color: navyDeep,
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Container(
                          width: 40,
                          height: 5,
                          decoration: BoxDecoration(
                            color: electricBlue,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 30),
                        Text(
                          "Jangan khawatir! Masukkan email yang terdaftar dan kami akan mengirimkan link untuk mengatur ulang kata sandi Anda.",
                          style: TextStyle(
                            color: Colors.blueGrey.shade600,
                            fontSize: 15,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 40),
                        
                        // Input Field Email
                        Text(
                          "EMAIL INSTITUSI",
                          style: TextStyle(
                            color: navyDeep.withOpacity(0.6),
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: emailController,
                          style: const TextStyle(fontWeight: FontWeight.bold, color: navyDeep),
                          decoration: InputDecoration(
                            hintText: "example@student.ac.id",
                            hintStyle: TextStyle(color: navyDeep.withOpacity(0.2), fontWeight: FontWeight.normal),
                            prefixIcon: const Icon(Icons.mail_outline_rounded, color: electricBlue),
                            filled: true,
                            fillColor: Colors.white,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide(color: Colors.blueGrey.shade100, width: 1),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: const BorderSide(color: electricBlue, width: 2),
                            ),
                            contentPadding: const EdgeInsets.symmetric(vertical: 20),
                          ),
                        ),
                        
                        const SizedBox(height: 40),
                        
                        // Tombol Submit
                        GestureDetector(
                          onTap: _isLoading ? null : _handleResetPassword,
                          child: Container(
                            width: double.infinity,
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              gradient: const LinearGradient(
                                colors: [electricBlue, accentBlue],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: electricBlue.withOpacity(0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Center(
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                                    )
                                  : const Text(
                                      "KIRIM INSTRUKSI",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        Center(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: RichText(
                              text: const TextSpan(
                                text: "Ingat kata sandi? ",
                                style: TextStyle(color: Colors.grey),
                                children: [
                                  TextSpan(
                                    text: "Login di sini",
                                    style: TextStyle(color: electricBlue, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
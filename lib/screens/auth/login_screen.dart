import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info4u/providers/auth_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'lupa_sandi.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  bool _isLoading = false;
  bool _isPasswordVisible = false;

  static const Color navyDeep = Color(0xFF0A2647);
  static const Color electricBlue = Color(0xFF2C74B3);
  static const Color softAzure = Color(0xFFEDF2FB);
  static const Color accentBlue = Color(0xFF0A4D68);

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor:
            isError ? const Color(0xFFD32F2F) : const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Future<String> _checkUserRole(String email) async {
    final guruQuery = await FirebaseFirestore.instance
        .collection('guru')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
    if (guruQuery.docs.isNotEmpty) return 'admin';

    final siswaQuery = await FirebaseFirestore.instance
        .collection('siswa')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
    if (siswaQuery.docs.isNotEmpty) return 'siswa';

    return 'none';
  }

  Future<void> _handleLogin() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      _showSnackBar('Harap isi semua kolom', isError: true);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final error = await ref.read(authControllerProvider).signIn(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          );

      if (error == null) {
        final userRole = await _checkUserRole(emailController.text.trim());
        if (!mounted) return;

        setState(() => _isLoading = false);

        if (userRole == 'admin') {
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/dashboard', (route) => false);
        } else if (userRole == 'siswa') {
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/home-siswa', (route) => false);
        } else {
          _showSnackBar('Profil tidak ditemukan.', isError: true);
          await ref.read(authControllerProvider).signOut();
        }
      } else {
        if (!mounted) return;
        setState(() => _isLoading = false);
        _showSnackBar(error, isError: true);
      }
    } catch (_) {
      setState(() => _isLoading = false);
      _showSnackBar('Kesalahan sistem, coba lagi', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFF5F8FF),
                    Color(0xFFEDF2FB),
                    Colors.white,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -100,
            right: -100,
            child: _buildDecorativeShape(350, electricBlue.withOpacity(0.05)),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: _buildDecorativeShape(300, navyDeep.withOpacity(0.03)),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 60),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: electricBlue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: electricBlue.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: const Text(
                                "INFO4U PORTAL",
                                style: TextStyle(
                                  color: electricBlue,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              "Selamat Datang",
                              style: TextStyle(
                                color: navyDeep,
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              "Masuk ke akun Anda",
                              style: TextStyle(
                                color: navyDeep.withOpacity(0.6),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [electricBlue, accentBlue],
                                ),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 50),
                        Center(
                          child: Hero(
                            tag: 'logo',
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: softAzure,
                                boxShadow: [
                                  BoxShadow(
                                    color: electricBlue.withOpacity(0.1),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                'assets/images/logo.png',
                                height: 120,
                                fit: BoxFit.contain,
                                errorBuilder:
                                    (context, error, stackTrace) =>
                                        const Icon(
                                  Icons.school_rounded,
                                  size: 80,
                                  color: navyDeep,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 50),
                        Column(
                          children: [
                            _buildModernInput(
                              controller: emailController,
                              hint: "Email",
                              icon: Icons.alternate_email_rounded,
                              focusNode: _emailFocus,
                              onSubmitted: (_) =>
                                  _passwordFocus.requestFocus(),
                            ),
                            const SizedBox(height: 20),
                            _buildModernInput(
                              controller: passwordController,
                              hint: "Kata Sandi",
                              icon: Icons.lock_outline_rounded,
                              isPassword: true,
                              isPasswordVisible: _isPasswordVisible,
                              focusNode: _passwordFocus,
                              onToggle: () => setState(
                                  () => _isPasswordVisible =
                                      !_isPasswordVisible),
                              onSubmitted: (_) => _handleLogin(),
                            ),
                            const SizedBox(height: 15),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const LupaSandiScreen(),
                                  ),
                                ),
                                child: const Text(
                                  "Lupa sandi?",
                                  style: TextStyle(
                                    color: electricBlue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),
                            _buildActionButton(),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecorativeShape(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildModernInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool isPasswordVisible = false,
    FocusNode? focusNode,
    VoidCallback? onToggle,
    Function(String)? onSubmitted,
  }) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(16),
      color: Colors.white,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          obscureText: isPassword && !isPasswordVisible,
          onSubmitted: onSubmitted,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: navyDeep,
            fontSize: 15,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: navyDeep.withOpacity(0.3),
            ),
            prefixIcon: Container(
              margin: const EdgeInsets.only(left: 10),
              child: Icon(
                icon,
                color: electricBlue,
                size: 22,
              ),
            ),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      isPasswordVisible
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      color: electricBlue.withOpacity(0.5),
                      size: 20,
                    ),
                    onPressed: onToggle,
                  )
                : null,
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton() {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [navyDeep, electricBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: _isLoading
            ? []
            : [
                BoxShadow(
                  color: navyDeep.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: _isLoading ? null : _handleLogin,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: _isLoading
                ? const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "MASUK",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          letterSpacing: 1.5,
                        ),
                      ),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward_rounded,
                          size: 18, color: Colors.white),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

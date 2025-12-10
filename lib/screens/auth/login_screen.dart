import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info4u/providers/auth_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  final Color primaryBlue = const Color(0xFF4A90E2);
  final Color darkBlue = const Color(0xFF1E88E5);

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<String> _checkUserRole(String email) async {
    final guruQuery = await FirebaseFirestore.instance
        .collection('guru')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    if (guruQuery.docs.isNotEmpty) {
      return 'admin';
    }

    final siswaQuery = await FirebaseFirestore.instance
        .collection('siswa')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    if (siswaQuery.docs.isNotEmpty) {
      return 'siswa';
    }

    return 'none';
  }

  Future<void> _handleLogin() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      _showSnackBar('Email dan Password tidak boleh kosong', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final String email = emailController.text.trim();
    final String password = passwordController.text.trim();

    final error = await ref.read(authControllerProvider).signIn(
          email: email,
          password: password,
        );

    if (error == null) {
      final userRole = await _checkUserRole(email);
      
      setState(() => _isLoading = false);

      if (userRole == 'admin') {
        _showSnackBar('Login berhasil sebagai Admin!', isError: false);
        Navigator.of(context).pushNamedAndRemoveUntil('/dashboard', (route) => false);
      } else if (userRole == 'siswa') {
        _showSnackBar('Login berhasil sebagai Siswa!', isError: false);
        Navigator.of(context).pushNamedAndRemoveUntil('/home-siswa', (route) => false);
      } else {
        _showSnackBar('Data profil Anda tidak ditemukan. Hubungi Admin.', isError: true);
        await ref.read(authControllerProvider).signOut();
      }
      
    } else {
      setState(() => _isLoading = false);
      _showSnackBar(error, isError: true);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildAppHeader(),
              const SizedBox(height: 40),
              _inputField(
                controller: emailController,
                label: 'Email',
                icon: Icons.person_outline,
                focusNode: _emailFocus,
                onSubmitted: (_) => _passwordFocus.requestFocus(),
              ),
              const SizedBox(height: 16),
              _inputField(
                controller: passwordController,
                label: 'Password',
                icon: Icons.lock_outline,
                isPassword: true,
                isPasswordVisible: _isPasswordVisible,
                focusNode: _passwordFocus,
                onToggleVisibility: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                },
                onSubmitted: (_) => _handleLogin(),
              ),
              const SizedBox(height: 40),
              _buildLoginButton(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppHeader() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: primaryBlue.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: primaryBlue, width: 2),
          ),
          child: Icon(
            Icons.school,
            size: 48,
            color: darkBlue,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'info4u',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: darkBlue,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Selamat Datang Kembali!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginButton() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: darkBlue,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 8,
      ),
      onPressed: _isLoading ? null : _handleLogin,
      child: _isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),
            )
          : const Text(
              'MASUK',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    bool isPasswordVisible = false,
    FocusNode? focusNode,
    VoidCallback? onToggleVisibility,
    ValueChanged<String>? onSubmitted,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      obscureText: isPassword && !isPasswordVisible,
      keyboardType: isPassword ? TextInputType.text : TextInputType.emailAddress,
      textInputAction: isPassword ? TextInputAction.done : TextInputAction.next,
      onSubmitted: onSubmitted,
      style: TextStyle(color: darkBlue),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: darkBlue.withOpacity(0.8)),
        prefixIcon: Icon(icon, color: primaryBlue),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  color: Colors.grey.shade600,
                ),
                onPressed: onToggleVisibility,
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: darkBlue, width: 2),
        ),
        filled: true,
        fillColor: primaryBlue.withOpacity(0.05),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      ),
    );
  }
}
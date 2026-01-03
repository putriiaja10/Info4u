import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:developer';

class SiswaUpdateProfileScreen extends ConsumerStatefulWidget {
  const SiswaUpdateProfileScreen({super.key});

  @override
  ConsumerState<SiswaUpdateProfileScreen> createState() =>
      _SiswaUpdateProfileScreenState();
}

class _SiswaUpdateProfileScreenState
    extends ConsumerState<SiswaUpdateProfileScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController cNis = TextEditingController();
  final TextEditingController cNama = TextEditingController();
  final TextEditingController cEmail = TextEditingController();
  final TextEditingController cKelas = TextEditingController();
  final TextEditingController cNoHp = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = true;

  // Ubah warna utama di sini agar sesuai tema
  static const Color navyDeep = Color(0xFF0A2647);
  static const Color electricBlue = Color(0xFF2C74B3);
  static const Color softBlueBg = Color(0xFFF5F8FF);

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final User? user = _auth.currentUser;
      if (user != null) {
        final querySnapshot = await _firestore
            .collection('siswa')
            .where('email', isEqualTo: user.email)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          final data = querySnapshot.docs.first.data();
          setState(() {
            cNis.text = (data['nis'] ?? '').toString();
            cNama.text = (data['nama'] ?? '').toString();
            cEmail.text = (data['email'] ?? '').toString();
            cKelas.text = (data['kelas'] ?? '').toString();
            cNoHp.text = (data['noHp'] ?? '').toString();
          });
        }
      }
    } catch (e) {
      log(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final User? user = _auth.currentUser;
        if (user != null) {
          final querySnapshot = await _firestore
              .collection('siswa')
              .where('email', isEqualTo: user.email)
              .get();

          if (querySnapshot.docs.isNotEmpty) {
            final docId = querySnapshot.docs.first.id;
            await _firestore.collection('siswa').doc(docId).update({
              'email': cEmail.text,
              'kelas': cKelas.text,
              'noHp': cNoHp.text,
            });

            if (mounted) {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: const Text(
                    'BERHASIL',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  content: const Text(
                    'Profil Anda berhasil diperbarui.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK', style: TextStyle(color: electricBlue)),
                    ),
                  ],
                ),
              );
            }
          }
        }
      } catch (e) {
        log(e.toString());
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  InputDecoration _inputDecoration(String label,
      {bool disabled = false}) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: navyDeep.withOpacity(0.7)),
      filled: true,
      fillColor:
          disabled ? const Color(0xFFF1F3F6) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: electricBlue, // Ganti ke electricBlue
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softBlueBg, // Ganti ke softBlueBg
      appBar: AppBar(
        elevation: 0,
        backgroundColor: navyDeep, // Ganti ke navyDeep
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'UBAH PROFIL',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: electricBlue))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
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
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: cNis,
                            readOnly: true,
                            decoration:
                                _inputDecoration('NIS', disabled: true),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: cNama,
                            readOnly: true,
                            decoration:
                                _inputDecoration('Nama', disabled: true),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: cEmail,
                            decoration: _inputDecoration('Email'),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: cKelas,
                            decoration: _inputDecoration('Kelas'),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: cNoHp,
                            keyboardType: TextInputType.phone,
                            decoration:
                                _inputDecoration('Nomor Handphone'),
                          ),
                          const SizedBox(height: 28),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: electricBlue, // Ganti ke electricBlue
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(14),
                                ),
                              ),
                              onPressed:
                                  _isLoading ? null : _updateProfile,
                              child: const Text(
                                'SIMPAN PERUBAHAN',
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
                ],
              ),
            ),
    );
  }
}
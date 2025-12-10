import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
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
  final String _siswaId = FirebaseAuth.instance.currentUser!.uid;

  final TextEditingController cNama = TextEditingController();
  final TextEditingController cKelas = TextEditingController();
  final TextEditingController cNoHp = TextEditingController();
  final TextEditingController cTanggalLahir = TextEditingController();

  String _nis = '';

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = true;
  final Color primaryBlue = const Color(0xFF4A90E2);

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final doc = await _firestore.collection('siswa').doc(_siswaId).get();
      if (doc.exists) {
        final data = doc.data()!;
        cNama.text = data['nama'] ?? '';
        cKelas.text = data['kelas'] ?? '';
        cNoHp.text = data['noHp'] ?? '';
        _nis = data['nis'] ?? '';

        if (data['tanggalLahir'] != null) {
          DateTime date;
          if (data['tanggalLahir'] is Timestamp) {
            date = (data['tanggalLahir'] as Timestamp).toDate();
          } else {
            date = DateTime.tryParse(data['tanggalLahir']) ?? DateTime.now();
          }
          cTanggalLahir.text = DateFormat('yyyy-MM-dd').format(date);
        }
      }
    } catch (e) {
      log('Error fetching data: $e'); // Log error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat data awal. Error: $e')),
        );
      }
    }
    setState(() {
      _isLoading = false; // Pastikan loading selesai, bahkan jika ada error
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? initialDate;
    try {
      if (cTanggalLahir.text.isNotEmpty) {
        initialDate = DateFormat('yyyy-MM-dd').parse(cTanggalLahir.text);
      }
    } catch (_) {
      initialDate = DateTime.now();
    }
    initialDate ??= DateTime.now();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        cTanggalLahir.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _updateProfile() async {
    if (_formKey.currentState!.validate()) {
      log('Validasi Berhasil. Memulai Update...');
      setState(() {
        _isLoading = true;
      });

      try {
        await _firestore.collection('siswa').doc(_siswaId).set({
          'nama': cNama.text,
          'kelas': cKelas.text,
          'noHp': cNoHp.text,
          'tanggalLahir': cTanggalLahir.text,
        }, SetOptions(merge: true));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil berhasil diperbarui!')),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        log('Error updating profile: $e'); // Log error
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal memperbarui profil. Error: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false; // PASTIKAN LOADING STATE DIMATIKAN
          });
          log('Update selesai. _isLoading diatur ke false.');
        }
      }
    } else {
      log('Validasi Gagal.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ubah Profil"),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Tampilkan NIS sebagai teks read-only, bukan input,
                    // agar pengguna tahu identitasnya
                    if (_nis.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Text(
                          "NIS: $_nis",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],

                    // ... TextFormField lainnya (sudah benar)
                    TextFormField(
                      controller: cNama,
                      decoration: const InputDecoration(
                        labelText: "Nama Lengkap",
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Nama tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: cKelas,
                      decoration: const InputDecoration(
                        labelText: "Kelas",
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Kelas tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: cNoHp,
                      decoration: const InputDecoration(
                        labelText: "Nomor HP",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: _isLoading
                          ? null
                          : () => _selectDate(
                              context,
                            ), // Tombol harus tetap bisa diklik jika tidak loading
                      child: AbsorbPointer(
                        child: TextFormField(
                          controller: cTanggalLahir,
                          decoration: const InputDecoration(
                            labelText: "Tanggal Lahir (YYYY-MM-DD)",
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          validator: (value) => value!.isEmpty
                              ? 'Tanggal Lahir tidak boleh kosong'
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBlue,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _isLoading
                          ? null
                          : _updateProfile, // Tombol tidak bisa diklik HANYA saat _isLoading true
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : const Text(
                              "Simpan Perubahan",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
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

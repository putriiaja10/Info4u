import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/siswa_model.dart';

final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

final siswaProfileProvider = StreamProvider<SiswaModel>((ref) {
  final authState = ref.watch(authStateProvider);
  final user = authState.value;
  
  if (user == null || user.email == null) {
    return Stream.value(SiswaModel.empty()); 
  }
  
  final userEmail = user.email!;
  
  return FirebaseFirestore.instance
      .collection('siswa')
      .where('email', isEqualTo: userEmail)
      .limit(1)
      .snapshots()
      .map((snapshot) {
    if (snapshot.docs.isNotEmpty) {
      return SiswaModel.fromFirestore(snapshot.docs.first.data());
    }
    return SiswaModel.empty();
  });
});
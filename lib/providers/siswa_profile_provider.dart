import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final siswaProfileProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final user = FirebaseAuth.instance.currentUser;
  
  if (user == null || user.email == null) {
    return Stream.value({}); 
  }
  
  final userEmail = user.email!;
  
  return FirebaseFirestore.instance
      .collection('siswa')
      .where('email', isEqualTo: userEmail)
      .limit(1)
      .snapshots()
      .map((snapshot) {
    if (snapshot.docs.isNotEmpty) {
      return snapshot.docs.first.data() as Map<String, dynamic>;
    }
    return {};
  });
});
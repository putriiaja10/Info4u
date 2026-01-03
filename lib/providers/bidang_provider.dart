import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bidang_model.dart';

final bidangProvider = StreamProvider<List<BidangModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('bidang_studi')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => BidangModel.fromFirestore(doc.id, doc.data()))
          .toList());
});
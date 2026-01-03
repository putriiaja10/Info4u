import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/etika_model.dart';

final etikaProvider = StreamProvider<List<EtikaModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('tata_tertib')
      .orderBy('index')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => EtikaModel.fromFirestore(doc.data(), doc.id))
          .toList());
});
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info4u/models/search_item_model.dart';

final searchItemsProvider = Provider<List<SearchItemModel>>((ref) {
  return [
    SearchItemModel(name: 'Pengumuman', icon: Icons.notifications_rounded, color: const Color(0xFFD32F2F), route: 'pengumuman'),
    SearchItemModel(name: 'Kalender Akademik', icon: Icons.event_note_rounded, color: const Color(0xFF2E7D32), route: 'kalender'),
    SearchItemModel(name: 'SPP', icon: Icons.account_balance_wallet_rounded, color: const Color(0xFF6A1B9A), route: 'spp'),
    SearchItemModel(name: 'Lomba', icon: Icons.emoji_events_rounded, color: const Color(0xFFFF9800), route: 'lomba'),
    SearchItemModel(name: 'Guru', icon: Icons.people_alt_rounded, color: const Color(0xFF2C74B3), route: 'guru'),
    SearchItemModel(name: 'Jadwal', icon: Icons.schedule_rounded, color: const Color(0xFF009688), route: 'jadwal'),
    SearchItemModel(name: 'Ekskul', icon: Icons.sports_soccer_rounded, color: const Color(0xFF4CAF50), route: 'ekskul'),
    SearchItemModel(name: 'Etika', icon: Icons.collections_bookmark_rounded, color: const Color(0xFF3F51B5), route: 'etika'),
    SearchItemModel(name: 'Bidang', icon: Icons.workspaces_rounded, color: const Color(0xFF9C27B0), route: 'bidang'),
    SearchItemModel(name: 'Galeri', icon: Icons.photo_library_rounded, color: const Color.fromARGB(255, 159, 12, 12), route: 'ekskul'),
    SearchItemModel(name: 'Tanya AI', icon: Icons.auto_awesome_rounded, color: const Color(0xFF00BCD4), route: 'ai'),
    SearchItemModel(name: 'Profil', icon: Icons.person_pin_rounded, color: const Color(0xFF795548), route: 'profil'),
  ];
});
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/pengumuman_provider.dart';
import 'pengumuman_siswa_detail.dart';

class PengumumanSiswaScreen extends ConsumerStatefulWidget {
  const PengumumanSiswaScreen({super.key});

  @override
  ConsumerState<PengumumanSiswaScreen> createState() => _PengumumanSiswaScreenState();
}

class _PengumumanSiswaScreenState extends ConsumerState<PengumumanSiswaScreen> {
  static const Color navyDeep = Color(0xFF0A2647);
  static const Color softBlueBg = Color(0xFFF5F8FF);
  static const Color accentBlue = Color(0xFF2C74B3);
  static const Color white = Colors.white;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  
  bool _isSearching = false;
  List<DocumentSnapshot> _filteredList = [];
  List<DocumentSnapshot> _allPengumuman = [];

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _startSearch() {
    setState(() {
      _isSearching = true;
      _searchController.clear();
      _filteredList = List.from(_allPengumuman);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _filteredList = List.from(_allPengumuman);
    });
  }

  void _performSearch(String query) {
    if (query.isEmpty) {
      setState(() => _filteredList = List.from(_allPengumuman));
      return;
    }
    final filtered = _allPengumuman.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final judul = data["judul"]?.toString().toLowerCase() ?? "";
      final search = query.toLowerCase();
      return judul.contains(search);
    }).toList();
    setState(() => _filteredList = filtered);
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(0, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softBlueBg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: navyDeep,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: white, size: 20),
          onPressed: _isSearching ? _stopSearch : () => Navigator.pop(context),
        ),
        title: _isSearching ? _buildSearchField() : const Text(
          "Pengumuman",
          style: TextStyle(color: white, fontWeight: FontWeight.w800, fontSize: 18),
        ),
        centerTitle: true,
        actions: _isSearching ? [] : [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: white),
            onPressed: _startSearch,
          ),
        ],
      ),
      body: StreamBuilder<List<DocumentSnapshot>>(
        stream: ref.read(pengumumanProvider.notifier).streamPengumuman(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: accentBlue));
          }

          final list = snap.data ?? [];
          _allPengumuman = list;
          final displayList = _isSearching ? _filteredList : list;

          if (displayList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none_rounded, size: 60, color: Colors.grey.withOpacity(0.3)),
                  const SizedBox(height: 12),
                  Text("Tidak ada pengumuman", style: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }

          return ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            itemCount: displayList.length,
            itemBuilder: (_, index) {
              final data = displayList[index].data() as Map<String, dynamic>;
              final date = (data["tanggal"] as Timestamp).toDate();

              return GestureDetector(
                onTap: () => Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_) => PengumumanSiswaDetail(data: data))
                ),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: navyDeep.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: accentBlue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                data["kategori"]?.toString().toUpperCase() ?? "UMUM",
                                style: const TextStyle(color: accentBlue, fontSize: 9, fontWeight: FontWeight.w900),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              data["judul"] ?? "-",
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: navyDeep),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text("${date.day}/${date.month}/${date.year}", style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                                const SizedBox(width: 8),
                                Icon(Icons.circle, size: 4, color: Colors.grey.shade300),
                                const SizedBox(width: 8),
                                Text(data["dibuatOleh"] ?? "Admin", style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _scrollToTop,
        backgroundColor: accentBlue,
        mini: true,
        child: const Icon(Icons.arrow_upward_rounded, color: white),
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      focusNode: _searchFocusNode,
      style: const TextStyle(color: white),
      decoration: InputDecoration(
        hintText: 'Cari pengumuman...',
        hintStyle: TextStyle(color: white.withOpacity(0.5)),
        border: InputBorder.none,
        suffixIcon: IconButton(icon: const Icon(Icons.close, color: white, size: 18), onPressed: _clearSearch),
      ),
      onChanged: _performSearch,
    );
  }
}
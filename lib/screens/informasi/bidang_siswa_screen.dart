import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/bidang_provider.dart';
import '../../models/bidang_model.dart';

class BidangSiswaScreen extends ConsumerWidget {
  const BidangSiswaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bidangAsync = ref.watch(bidangProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A2647),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "BIDANG KEAHLIAN",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            height: 20,
            decoration: const BoxDecoration(
              color: Color(0xFF0A2647),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          Expanded(
            child: bidangAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: Color(0xFF2C74B3)),
              ),
              error: (err, _) => Center(child: Text("Error: $err")),
              data: (listBidang) => ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: listBidang.length,
                itemBuilder: (context, index) {
                  final item = listBidang[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2C74B3).withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.workspace_premium_rounded,
                            color: Color(0xFF2C74B3),
                          ),
                        ),
                        title: Text(
                          item.nama,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0A2647),
                            fontSize: 16,
                          ),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Divider(),
                                const SizedBox(height: 10),
                                const Text(
                                  "Kelebihan Jurusan:",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  item.deskripsi,
                                  style: TextStyle(
                                    color: Colors.blueGrey.shade700,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                const Text(
                                  "Peluang Karir:",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.green,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  item.peluang,
                                  style: const TextStyle(
                                    color: Colors.blueGrey,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
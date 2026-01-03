import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/jadwal_model.dart';
import '../../providers/jadwalsaya_provider.dart';

class JadwalSayaSiswaScreen extends ConsumerWidget {
  const JadwalSayaSiswaScreen({super.key});

  static const Color navyDeep = Color(0xFF0A2647);
  static const Color electricBlue = Color(0xFF2C74B3);
  static const Color softAzure = Color(0xFFF5F8FF);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jadwalAsync = ref.watch(jadwalStreamProvider);
    final logic = ref.watch(jadwalProviderNotifier);

    return Scaffold(
      backgroundColor: softAzure,
      appBar: AppBar(
        elevation: 2,
        backgroundColor: navyDeep,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'JADWAL SAYA',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            height: 15,
            decoration: const BoxDecoration(
              color: navyDeep,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
          ),
          Expanded(
            child: jadwalAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: electricBlue),
              ),
              error: (err, stack) =>
                  const Center(child: Text("Gagal memuat data jadwal")),
              data: (listJadwal) {
                if (listJadwal.isEmpty) {
                  return const Center(
                    child: Text("Belum ada jadwal yang ditambahkan"),
                  );
                }

                final hariList = [
                  'Senin',
                  'Selasa',
                  'Rabu',
                  'Kamis',
                  'Jumat',
                  'Sabtu',
                ];

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                  physics: const BouncingScrollPhysics(),
                  itemCount: hariList.length,
                  itemBuilder: (context, index) {
                    final hari = hariList[index];
                    final items = listJadwal
                        .where((j) => j.hari == hari)
                        .toList();

                    items.sort(
                      (a, b) => logic
                          .jamMasukMenit(a.jamMulai)
                          .compareTo(logic.jamMasukMenit(b.jamMulai)),
                    );

                    if (items.isEmpty) return const SizedBox.shrink();

                    return _buildTimelineSection(hari, items, context, ref);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: electricBlue,
        elevation: 4,
        onPressed: () => _showForm(context, ref),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
      ),
    );
  }

  Widget _buildTimelineSection(
    String hari,
    List<JadwalModel> items,
    BuildContext context,
    WidgetRef ref,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Row(
            children: [
              Text(
                hari.toUpperCase(),
                style: const TextStyle(
                  color: navyDeep,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Divider(thickness: 1, color: Colors.black12),
              ),
            ],
          ),
        ),
        ...items.map((item) => _buildModernCard(item, context, ref)),
      ],
    );
  }

  Widget _buildModernCard(
    JadwalModel item,
    BuildContext context,
    WidgetRef ref,
  ) {
    final logic = ref.read(jadwalProviderNotifier);
    final isEskul = item.tipe == 'eskul';

    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: electricBlue,
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Container(
                  width: 2,
                  color: electricBlue.withOpacity(0.2),
                ),
              ),
            ],
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    decoration: BoxDecoration(
                      color: isEskul ? Colors.orange : electricBlue,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(18),
                        bottomLeft: Radius.circular(18),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  isEskul
                                      ? (item.namaEskul ?? '-')
                                      : (item.mapel ?? '-'),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: navyDeep,
                                  ),
                                ),
                              ),
                              _buildActions(context, item, ref),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isEskul
                                ? 'Ekstrakurikuler'
                                : '${item.kelas ?? '-'} • ${item.guru ?? '-'}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blueGrey.shade400,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time_filled,
                                size: 14,
                                color: electricBlue,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${item.jamMulai} - ${item.jamSelesai}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: electricBlue,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context, JadwalModel item, WidgetRef ref) {
    final logic = ref.read(jadwalProviderNotifier);
    return Row(
      children: [
        GestureDetector(
          onTap: () => _showForm(context, ref, model: item),
          child: const Icon(
            Icons.edit_note_rounded,
            size: 22,
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () => logic.hapusJadwal(item.id),
          child: const Icon(
            Icons.delete_sweep_rounded,
            size: 22,
            color: Colors.redAccent,
          ),
        ),
      ],
    );
  }

  void _showForm(BuildContext context, WidgetRef ref, {JadwalModel? model}) {
    final logic = ref.read(jadwalProviderNotifier);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _FormJadwal(uid: logic.uid, model: model, accentColor: electricBlue),
    );
  }
}

class _FormJadwal extends ConsumerStatefulWidget {
  final String uid;
  final JadwalModel? model;
  final Color accentColor;
  const _FormJadwal({required this.uid, this.model, required this.accentColor});

  @override
  ConsumerState<_FormJadwal> createState() => _FormJadwalState();
}

class _FormJadwalState extends ConsumerState<_FormJadwal> {
  final hariList = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
  late String hari, tipe, mapel, eskul, jamMulai, jamSelesai, kelas, guru;

  @override
  void initState() {
    super.initState();
    hari = widget.model?.hari ?? 'Senin';
    tipe = widget.model?.tipe ?? 'pelajaran';
    mapel = widget.model?.mapel ?? '';
    eskul = widget.model?.namaEskul ?? '';
    jamMulai = widget.model?.jamMulai ?? '07.00';
    jamSelesai = widget.model?.jamSelesai ?? '08.00';
    kelas = widget.model?.kelas ?? '';
    guru = widget.model?.guru ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final logic = ref.read(jadwalProviderNotifier);
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 25),
            Text(
              widget.model == null ? "TAMBAH JADWAL" : "EDIT JADWAL",
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                color: Color(0xFF0A2647),
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: hari,
              items: hariList
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => hari = v!),
              decoration: const InputDecoration(
                labelText: 'Pilih Hari',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: tipe,
              items: const [
                DropdownMenuItem(value: 'pelajaran', child: Text('Pelajaran')),
                DropdownMenuItem(value: 'eskul', child: Text('Eskul')),
              ],
              onChanged: (v) => setState(() => tipe = v!),
              decoration: const InputDecoration(
                labelText: 'Tipe Kegiatan',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            if (tipe == 'pelajaran') ...[
              TextFormField(
                initialValue: mapel,
                decoration: const InputDecoration(
                  labelText: 'Mata Pelajaran',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => mapel = v,
              ),
              const SizedBox(height: 15),
              TextFormField(
                initialValue: kelas,
                decoration: const InputDecoration(
                  labelText: 'Kelas (contoh: XI-IPA 1)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => kelas = v,
              ),
              const SizedBox(height: 15),
              TextFormField(
                initialValue: guru,
                decoration: const InputDecoration(
                  labelText: 'Nama Guru',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => guru = v,
              ),
            ] else ...[
              TextFormField(
                initialValue: eskul,
                decoration: const InputDecoration(
                  labelText: 'Nama Ekstrakurikuler',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => eskul = v,
              ),
            ],
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: jamMulai,
                    decoration: const InputDecoration(
                      labelText: 'Mulai (00.00)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => jamMulai = v,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: TextFormField(
                    initialValue: jamSelesai,
                    decoration: const InputDecoration(
                      labelText: 'Selesai (00.00)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => jamSelesai = v,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.accentColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  await logic.simpanJadwal(
                    id: widget.model?.id,
                    data: {
                      'uid': widget.uid,
                      'hari': hari,
                      'tipe': tipe,
                      'mapel': tipe == 'pelajaran' ? mapel : null,
                      'nama': tipe == 'eskul' ? eskul : null,
                      'jamMulai': jamMulai,
                      'jamSelesai': jamSelesai,
                      'kelas': tipe == 'pelajaran' ? kelas : null,
                      'guru': tipe == 'pelajaran' ? guru : null,
                    },
                  );
                  if (mounted) Navigator.pop(context);
                },
                child: const Text(
                  'SIMPAN PERUBAHAN',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

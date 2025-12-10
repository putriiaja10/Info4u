import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class JadwalSayaSiswaScreen extends StatefulWidget {
  const JadwalSayaSiswaScreen({super.key});

  @override
  State<JadwalSayaSiswaScreen> createState() => _JadwalSayaSiswaScreenState();
}

class _JadwalSayaSiswaScreenState extends State<JadwalSayaSiswaScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _siswaId = FirebaseAuth.instance.currentUser!.uid;
  final Color primaryBlue = const Color(0xFF4A90E2);

  final List<String> hariList = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
  ];

  Stream<QuerySnapshot> _streamJadwal() {
    return _firestore
        .collection('jadwal_siswa')
        .where('siswaId', isEqualTo: _siswaId)
        .orderBy('hariIndex')
        .orderBy('waktu')
        .snapshots();
  }

  Map<String, List<DocumentSnapshot>> _groupJadwalByDay(List<DocumentSnapshot> documents) {
    Map<String, List<DocumentSnapshot>> grouped = {};
    for (var doc in documents) {
      final data = doc.data() as Map<String, dynamic>;
      final hari = data['hari'] as String;
      
      if (!grouped.containsKey(hari)) {
        grouped[hari] = [];
      }
      grouped[hari]!.add(doc);
    }
    
    final sortedKeys = grouped.keys.toList()..sort((a, b) => 
      hariList.indexOf(a) - hariList.indexOf(b)
    );

    Map<String, List<DocumentSnapshot>> sortedGrouped = {};
    for (var key in sortedKeys) {
      sortedGrouped[key] = grouped[key]!;
    }
    
    return sortedGrouped;
  }

  Future<void> _addOrUpdateJadwal({
    String? docId, 
    Map<String, dynamic>? currentData
  }) async {
    final bool isUpdating = docId != null;
    final TextEditingController hariController = TextEditingController(text: currentData?['hari']);
    final TextEditingController pelajaranController = TextEditingController(text: currentData?['pelajaran']);
    final TextEditingController waktuController = TextEditingController(text: currentData?['waktu']);
    
    int? initialHariIndex = currentData?['hariIndex'];
    int selectedHariIndex = initialHariIndex ?? 1;

    if (!isUpdating && hariController.text.isEmpty) {
      hariController.text = hariList[selectedHariIndex - 1];
    }

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateSB) {
            return AlertDialog(
              title: Text(isUpdating ? 'Ubah Jadwal' : 'Tambah Jadwal'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      decoration: const InputDecoration(labelText: "Hari"),
                      value: selectedHariIndex,
                      items: List.generate(hariList.length, (index) {
                        return DropdownMenuItem(
                          value: index + 1,
                          child: Text(hariList[index]),
                        );
                      }),
                      onChanged: (int? newValue) {
                        if (newValue != null) {
                          setStateSB(() {
                            selectedHariIndex = newValue;
                            hariController.text = hariList[newValue - 1];
                          });
                        }
                      },
                    ),
                    TextField(
                      controller: pelajaranController,
                      decoration: const InputDecoration(labelText: "Mata Pelajaran"),
                    ),
                    GestureDetector(
                      onTap: () async {
                        final TimeOfDay? picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                          builder: (context, child) {
                            return MediaQuery(
                              data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          final timeString = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                          waktuController.text = timeString;
                        }
                      },
                      child: AbsorbPointer(
                        child: TextField(
                          controller: waktuController,
                          decoration: const InputDecoration(
                            labelText: "Waktu Mulai (HH:MM)",
                            suffixIcon: Icon(Icons.access_time),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isUpdating ? () async {
                    if (hariController.text.isEmpty || pelajaranController.text.isEmpty || waktuController.text.isEmpty) {
                      return;
                    }

                    final data = {
                      'siswaId': _siswaId,
                      'hari': hariController.text,
                      'hariIndex': selectedHariIndex,
                      'pelajaran': pelajaranController.text,
                      'waktu': waktuController.text,
                    };

                    await _firestore.collection('jadwal_siswa').doc(docId).update(data);
                    Navigator.pop(context);
                  } : () async {
                    if (hariController.text.isEmpty || pelajaranController.text.isEmpty || waktuController.text.isEmpty) {
                      return;
                    }

                    final data = {
                      'siswaId': _siswaId,
                      'hari': hariController.text,
                      'hariIndex': selectedHariIndex,
                      'pelajaran': pelajaranController.text,
                      'waktu': waktuController.text,
                    };

                    await _firestore.collection('jadwal_siswa').add(data);
                    
                    pelajaranController.clear();
                    waktuController.clear();
                    setStateSB(() {});

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Jadwal berhasil ditambahkan. Lanjut mengisi.')),
                    );
                  },
                  child: Text(isUpdating ? 'Ubah' : 'Tambah & Lanjut'),
                ),
                if (!isUpdating)
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Selesai'),
                  ),
              ],
            );
          }
        );
      },
    );
  }

  Future<void> _deleteJadwal(String docId) async {
    await _firestore.collection('jadwal_siswa').doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Pelajaran Saya'),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        onPressed: () => _addOrUpdateJadwal(),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _streamJadwal(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final List<DocumentSnapshot> documents = snapshot.data!.docs;
          if (documents.isEmpty) {
            return const Center(child: Text("Belum ada jadwal. Tambahkan jadwal Anda."));
          }
          
          final groupedJadwal = _groupJadwalByDay(documents);

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: groupedJadwal.keys.length,
            itemBuilder: (context, index) {
              final hari = groupedJadwal.keys.elementAt(index);
              final jadwalHariIni = groupedJadwal[hari]!;
              
              final today = DateFormat('EEEE').format(DateTime.now());
              final isToday = hari.toLowerCase() == today.toLowerCase();

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: isToday ? BorderSide(color: primaryBlue, width: 2) : BorderSide.none,
                ),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: Text(
                    hari,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: isToday ? primaryBlue : Colors.black87,
                    ),
                  ),
                  subtitle: Text("${jadwalHariIni.length} mata pelajaran"),
                  initiallyExpanded: isToday,
                  children: jadwalHariIni.map((doc) {
                    final item = doc.data() as Map<String, dynamic>;
                    final docId = doc.id;
                    
                    return ListTile(
                      leading: const Icon(Icons.class_outlined, color: Colors.grey),
                      title: Text(item['pelajaran'], style: const TextStyle(fontWeight: FontWeight.w600)),
                      trailing: Text(
                        item['waktu'],
                        style: TextStyle(fontWeight: FontWeight.bold, color: primaryBlue),
                      ),
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (context) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.edit, color: Colors.blue),
                                  title: const Text('Ubah Jadwal'),
                                  onTap: () {
                                    Navigator.pop(context);
                                    _addOrUpdateJadwal(docId: docId, currentData: item);
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.delete, color: Colors.red),
                                  title: const Text('Hapus Jadwal'),
                                  onTap: () {
                                    Navigator.pop(context);
                                    _deleteJadwal(docId);
                                  },
                                ),
                              ],
                            );
                          },
                        );
                      },
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
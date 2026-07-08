import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../controllers/dokumentasi_controllers.dart';
import '../models/dokumentasi_model.dart';



class _C {
  static const Color navy = Color(0xFF0A2647);
  static const Color background = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF17202A);
  static const Color textSecondary = Color(0xFF8A8F98);
  static const Color textMuted = Color(0xFFB6BAC2);
  static const Color divider = Color(0xFFEDEEF1);
  static const Color success = Color(0xFF1F9D63);
  static const Color danger = Color(0xFFD75A4A);
}

class TabDokumentasi extends ConsumerStatefulWidget {
  const TabDokumentasi({Key? key}) : super(key: key);

  @override
  ConsumerState<TabDokumentasi> createState() => _TabDokumentasiState();
}

class _TabDokumentasiState extends ConsumerState<TabDokumentasi> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();

  final List<Map<String, dynamic>> _listArsip = [
    {'judul': 'Nota Beli Spanduk', 'tanggal': '28 Jun 2026', 'jenis': 'Pengeluaran'},
    {'judul': 'Bukti Transfer Dana Desa', 'tanggal': '02 Jul 2026', 'jenis': 'Pemasukan'},
    {'judul': 'Nota Konsumsi Rapat', 'tanggal': '06 Jul 2026', 'jenis': 'Pengeluaran'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _tampilFormKegiatan(BuildContext context) {
    final namaController = TextEditingController();
    final lokasiController = TextEditingController();
    final deskripsiController = TextEditingController();
    DateTime? _tanggalPilih;
    File? _fotoFile;
    bool _isLoading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Input Kegiatan', style: TextStyle(color: _C.navy, fontWeight: FontWeight.bold)),
              content: IgnorePointer(
                ignoring: _isLoading,
                child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: namaController,
                      decoration: InputDecoration(labelText: 'Nama Kegiatan*', hintText: 'Misal: Rapat Pleno', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), isDense: true),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(border: Border.all(color: _C.divider), borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _tanggalPilih == null ? 'Tanggal Kegiatan*' : DateFormat('yyyy-MM-dd').format(_tanggalPilih!),
                              style: TextStyle(color: _tanggalPilih == null ? _C.textSecondary : _C.textPrimary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.calendar_today, size: 16, color: _C.navy),
                            label: const Text('Pilih', style: TextStyle(color: _C.navy)),
                            onPressed: () async {
                              final pickedDate = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime.now());
                              if (pickedDate != null) setStateDialog(() => _tanggalPilih = pickedDate);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: lokasiController,
                      decoration: InputDecoration(labelText: 'Lokasi*', hintText: 'Misal: Balai Banjar', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), isDense: true),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: deskripsiController,
                      maxLines: 3,
                      decoration: InputDecoration(labelText: 'Deskripsi Singkat*', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), isDense: true),
                    ),
                    const SizedBox(height: 16),
                    const Text('Foto Dokumentasi*', style: TextStyle(fontSize: 13, color: _C.textSecondary)),
                    const SizedBox(height: 8),
                    
                    // Area Foto
                    InkWell(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                          builder: (BuildContext bottomSheetContext) {
                            return SafeArea(
                              child: Wrap(
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Text('Pilih Sumber Foto', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.camera_alt_outlined, color: _C.navy),
                                    title: const Text('Ambil dari Kamera'),
                                    onTap: () async {
                                      Navigator.pop(bottomSheetContext);
                                      final swPick = Stopwatch()..start();
                                      final XFile? gambar = await _picker.pickImage(
                                        source: ImageSource.camera, 
                                        imageQuality: 50, 
                                        maxWidth: 1080, 
                                        maxHeight: 1080,
                                      );
                                      swPick.stop();
                                      print('⏳ [LOG] pickImage (Camera) memakan waktu: ${swPick.elapsedMilliseconds} ms');
                                      if (gambar != null) setStateDialog(() => _fotoFile = File(gambar.path));
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.photo_library_outlined, color: _C.navy),
                                    title: const Text('Upload dari Galeri'),
                                    onTap: () async {
                                      Navigator.pop(bottomSheetContext);
                                      final swPick = Stopwatch()..start();
                                      final XFile? gambar = await _picker.pickImage(
                                        source: ImageSource.gallery, 
                                        imageQuality: 50, 
                                        maxWidth: 1080, 
                                        maxHeight: 1080,
                                      );
                                      swPick.stop();
                                      print('⏳ [LOG] pickImage (Gallery) memakan waktu: ${swPick.elapsedMilliseconds} ms');
                                      if (gambar != null) setStateDialog(() => _fotoFile = File(gambar.path));
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                      child: Container(
                        height: 120,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFAFA),
                          border: Border.all(color: _C.divider),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: _fotoFile == null
                            ? const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo_outlined, color: _C.textSecondary, size: 28),
                                  SizedBox(height: 8),
                                  Text('Ketuk untuk pilih foto', style: TextStyle(color: _C.textSecondary, fontSize: 12)),
                                ],
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(_fotoFile!, fit: BoxFit.cover, width: double.infinity, cacheHeight: 300),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(dialogContext), 
                  child: const Text('Batal', style: TextStyle(color: _C.textSecondary))
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _C.navy, 
                    foregroundColor: Colors.white, 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                  ),
                  onPressed: _isLoading ? null : () async {
                    if (namaController.text.trim().isEmpty || _tanggalPilih == null || lokasiController.text.trim().isEmpty || deskripsiController.text.trim().isEmpty || _fotoFile == null) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mohon lengkapi semua data dan foto!')));
                      return;
                    }

                    setStateDialog(() { _isLoading = true; });
                    bool isSuccess = false;
                    final swTotal = Stopwatch()..start();

                    try {
                      // 1. Upload Foto (nama file dihasilkan otomatis di repository)
                      final swRepoUpload = Stopwatch()..start();
                      final String fotoUrl = await ref.read(dokumentasiRepositoryProvider).uploadFoto(_fotoFile!);
                      swRepoUpload.stop();
                      print('⏳ [LOG] Eksekusi Repo uploadFoto memakan waktu: ${swRepoUpload.elapsedMilliseconds} ms');

                      // 2. Simpan Data
                      final dokumentasiBaru = DokumentasiModel(
                        namaKegiatan: namaController.text.trim(),
                        tanggalKegiatan: DateFormat('yyyy-MM-dd').format(_tanggalPilih!),
                        lokasi: lokasiController.text.trim(),
                        deskripsi: deskripsiController.text.trim(),
                        fotoUrl: fotoUrl,
                      );

                      final swDB = Stopwatch()..start();
                      await ref.read(dokumentasiRepositoryProvider).tambahKegiatan(dokumentasiBaru);
                      swDB.stop();
                      print('⏳ [LOG] Eksekusi Repo tambahKegiatan memakan waktu: ${swDB.elapsedMilliseconds} ms');

                      // 3. Refresh Provider
                      final swInvalidate = Stopwatch()..start();
                      ref.invalidate(daftarKegiatanProvider);
                      swInvalidate.stop();
                      print('⏳ [LOG] Eksekusi ref.invalidate memakan waktu: ${swInvalidate.elapsedMilliseconds} ms');

                      isSuccess = true;
                    } catch (e) {
                      print('❌ [LOG] Exception tertangkap saat simpan: $e');
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
                      }
                    } finally {
                      swTotal.stop();
                      print('⏳ [LOG] TOTAL PROSES SIMPAN (Tombol ditekan s/d finally): ${swTotal.elapsedMilliseconds} ms');
                      if (!isSuccess) {
                        setStateDialog(() { _isLoading = false; });
                      }
                    }

                    if (isSuccess && context.mounted) {
                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kegiatan berhasil disimpan!')));
                    }
                  },
                  child: _isLoading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.background,
      appBar: AppBar(
        backgroundColor: _C.background,
        elevation: 0,
        title: const Text('Arsip', style: TextStyle(fontWeight: FontWeight.w700, color: _C.textPrimary, fontSize: 20)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: _C.navy,
          unselectedLabelColor: _C.textMuted,
          indicatorColor: _C.navy,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(text: 'Bukti Kas'),
            Tab(text: 'Kegiatan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // TAB 1: BUKTI KAS (Tidak Dirubah)
          ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            itemCount: _listArsip.length,
            separatorBuilder: (context, index) => Container(height: 1, color: _C.divider),
            itemBuilder: (context, index) {
              final arsip = _listArsip[index];
              final isMasuk = arsip['jenis'] == 'Pemasukan';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    const Icon(Icons.description_outlined, color: _C.navy, size: 20),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(arsip['judul'], style: const TextStyle(fontWeight: FontWeight.w600, color: _C.textPrimary, fontSize: 14.5)),
                          const SizedBox(height: 2),
                          Text(arsip['tanggal'], style: const TextStyle(fontSize: 12, color: _C.textMuted)),
                        ],
                      ),
                    ),
                    Text(arsip['jenis'], style: TextStyle(color: isMasuk ? _C.success : _C.danger, fontWeight: FontWeight.w700, fontSize: 12)),
                  ],
                ),
              );
            },
          ),
          
          // TAB 2: KEGIATAN (Riwayat Kegiatan yg Terintegrasi Database)
          ref.watch(daftarKegiatanProvider).when(
            loading: () => const Center(child: CircularProgressIndicator(color: _C.navy)),
            error: (err, stack) => Center(child: Text('Terjadi kesalahan:\n$err', textAlign: TextAlign.center)),
            data: (listKegiatan) {
              if (listKegiatan.isEmpty) {
                return const Center(child: Text('Belum ada riwayat kegiatan.', style: TextStyle(color: _C.textSecondary)));
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 80), // Padding bawah utk tombol FAB
                itemCount: listKegiatan.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final kegiatan = listKegiatan[index];
                  return Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: _C.divider),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Foto Cover
                        Image.network(
                          kegiatan.fotoUrl,
                          width: double.infinity,
                          height: 180,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            height: 180,
                            color: _C.divider,
                            child: const Center(child: Icon(Icons.broken_image_outlined, color: _C.textMuted, size: 40)),
                          ),
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: 180,
                              color: _C.divider,
                              child: const Center(child: CircularProgressIndicator(color: _C.navy)),
                            );
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(kegiatan.namaKegiatan, style: const TextStyle(fontWeight: FontWeight.w700, color: _C.navy, fontSize: 16)),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today_outlined, size: 14, color: _C.textSecondary),
                                  const SizedBox(width: 6),
                                  Text(kegiatan.tanggalKegiatan, style: const TextStyle(color: _C.textSecondary, fontSize: 13)),
                                  const SizedBox(width: 16),
                                  const Icon(Icons.location_on_outlined, size: 14, color: _C.textSecondary),
                                  const SizedBox(width: 6),
                                  Expanded(child: Text(kegiatan.lokasi, style: const TextStyle(color: _C.textSecondary, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(kegiatan.deskripsi, style: const TextStyle(color: _C.textPrimary, fontSize: 13.5, height: 1.4)),
                            ],
                          ),
                        )
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      floatingActionButton: _tabController.index == 1 
        ? FloatingActionButton(
            onPressed: () => _tampilFormKegiatan(context),
            backgroundColor: _C.navy,
            child: const Icon(Icons.add, color: Colors.white),
          )
        : null,
    );
  }
}
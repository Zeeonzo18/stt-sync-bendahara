import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../controllers/transaksi_controllers.dart';
import '../models/transaksi_model.dart';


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

String _formatRupiah(num value) {
  final str = value.toInt().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i != 0 && (str.length - i) % 3 == 0) buffer.write('.');
    buffer.write(str[i]);
  }
  return buffer.toString();
}

String _formatTanggal(DateTime? date) {
  if (date == null) return '-';
  // Memformat tanggal menjadi seperti "06 Jul 2026"
  return DateFormat('dd MMM yyyy').format(date);
}

// 1. Mengubah StatefulWidget menjadi ConsumerWidget
class TabKas extends ConsumerWidget {
  const TabKas({Key? key}) : super(key: key);

  void _tampilFormTransaksi(BuildContext context, WidgetRef ref) {
    final judulController = TextEditingController();
    final nominalController = TextEditingController();
    String _jenisTransaksi = 'kas_masuk'; // Disesuaikan dengan enum Supabase
    File? _buktiFoto;
    final ImagePicker _picker = ImagePicker();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Catat Transaksi', style: TextStyle(fontWeight: FontWeight.bold, color: _C.navy)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: judulController,
                      decoration: InputDecoration(labelText: 'Keterangan', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nominalController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: 'Nominal', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _jenisTransaksi,
                      decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                      items: const [
                        DropdownMenuItem(value: 'kas_masuk', child: Text('Pemasukan')),
                        DropdownMenuItem(value: 'kas_keluar', child: Text('Pengeluaran')),
                      ],
                      onChanged: (val) => setStateDialog(() => _jenisTransaksi = val!),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () async {
                        final XFile? gambar = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
                        if (gambar != null) setStateDialog(() => _buktiFoto = File(gambar.path));
                      },
                      child: Container(
                        height: 90,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFAFA),
                          border: Border.all(color: _C.divider),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: _buktiFoto == null
                            ? const Center(child: Icon(Icons.add_a_photo_outlined, color: _C.textSecondary))
                            : ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.file(_buktiFoto!, fit: BoxFit.cover)),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: _C.navy, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: () async {
                    if (judulController.text.isNotEmpty && nominalController.text.isNotEmpty) {
                      try {
                        // TODO: Logika upload foto ke Supabase Storage akan disisipkan di sini (Fase 4)
                        
                        final transaksiBaru = TransaksiModel(
                          jenisTransaksi: _jenisTransaksi,
                          nominal: double.parse(nominalController.text),
                          keterangan: judulController.text,
                          tanggalTransaksi: DateTime.now(),
                          // statusPembayaran dan buktiTransaksi akan diisi nanti
                        );

                        // Memanggil fungsi simpan ke Supabase melalui repository
                        await ref.read(transaksiRepositoryProvider).tambahTransaksi(transaksiBaru);
                        
                        // Me-refresh aliran data agar UI terupdate
                        ref.invalidate(daftarTransaksiProvider);
                        
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaksi berhasil dicatat')));
                        }
                      } catch (e) {
                         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
                      }
                    }
                  },
                  child: const Text('Simpan', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 2. Memantau aliran data transaksi dari backend
    final transaksiAsync = ref.watch(daftarTransaksiProvider);

    return Scaffold(
      backgroundColor: _C.background,
      appBar: AppBar(
        backgroundColor: _C.background,
        elevation: 0,
        title: const Text('Buku Kas', style: TextStyle(fontWeight: FontWeight.w700, color: _C.textPrimary, fontSize: 20)),
      ),
      body: transaksiAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: _C.navy)),
        error: (err, stack) => Center(child: Text('Terjadi kesalahan: $err')),
        data: (listTransaksi) {
          
          // 3. Kalkulasi dinamis berdasarkan data aktual
          double totalMasuk = 0;
          double totalKeluar = 0;
          
          for (var t in listTransaksi) {
            // Kita menghitung dedosan lunas sebagai pemasukan
            if (t.jenisTransaksi == 'kas_masuk' || (t.jenisTransaksi == 'dedosan' && t.statusPembayaran == 'lunas')) {
              totalMasuk += t.nominal;
            } else if (t.jenisTransaksi == 'kas_keluar') {
              totalKeluar += t.nominal;
            }
          }
          
          final double saldoKas = totalMasuk - totalKeluar;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
                  decoration: BoxDecoration(color: _C.navy, borderRadius: BorderRadius.circular(28)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('TOTAL SALDO KAS', style: TextStyle(color: Colors.white38, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      Text('Rp ${_formatRupiah(saldoKas)}', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.8)),
                      const SizedBox(height: 20),
                      Container(height: 1, color: Colors.white.withOpacity(0.1)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Masuk', style: TextStyle(color: Colors.white38, fontSize: 11)),
                                const SizedBox(height: 3),
                                Text('Rp ${_formatRupiah(totalMasuk)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Keluar', style: TextStyle(color: Colors.white38, fontSize: 11)),
                                const SizedBox(height: 3),
                                Text('Rp ${_formatRupiah(totalKeluar)}', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700, fontSize: 15)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: const [
                    Text('RIWAYAT TRANSAKSI', style: TextStyle(fontSize: 11.5, letterSpacing: 1, fontWeight: FontWeight.w600, color: _C.textSecondary)),
                  ],
                ),
              ),
              Expanded(
                child: listTransaksi.isEmpty 
                    ? const Center(child: Text('Belum ada transaksi', style: TextStyle(color: _C.textSecondary)))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        itemCount: listTransaksi.length,
                        separatorBuilder: (context, index) => Container(height: 1, color: _C.divider),
                        itemBuilder: (context, index) {
                          final trx = listTransaksi[index];
                          // Validasi jenis transaksi
                          final isMasuk = trx.jenisTransaksi == 'kas_masuk' || trx.jenisTransaksi == 'dedosan';
                          
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Row(
                              children: [
                                Icon(
                                  isMasuk ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                                  color: isMasuk ? _C.success : _C.danger,
                                  size: 20,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(trx.keterangan ?? 'Transaksi', style: const TextStyle(fontWeight: FontWeight.w600, color: _C.textPrimary, fontSize: 14.5)),
                                      const SizedBox(height: 3),
                                      Text(_formatTanggal(trx.tanggalTransaksi), style: const TextStyle(color: _C.textMuted, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${isMasuk ? '+' : '-'} Rp ${_formatRupiah(trx.nominal)}',
                                  style: TextStyle(fontWeight: FontWeight.w700, color: isMasuk ? _C.success : _C.danger, fontSize: 13.5),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _tampilFormTransaksi(context, ref),
        backgroundColor: _C.navy,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
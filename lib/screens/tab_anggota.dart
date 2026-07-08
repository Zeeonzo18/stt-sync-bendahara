import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/anggota_model.dart'; 
import '../controllers/anggota_controllers.dart'; 
import '../controllers/transaksi_controllers.dart';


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

class TabAnggota extends ConsumerStatefulWidget {
  const TabAnggota({Key? key}) : super(key: key);

  @override
  ConsumerState<TabAnggota> createState() => _TabAnggotaState();
}

class _TabAnggotaState extends ConsumerState<TabAnggota> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = ''; 

  void _cariAnggota(String query) {
    setState(() {
      _searchQuery = query;
    });
  }
  
  void _tampilFormTambahAnggota(BuildContext context) {
    final namaController = TextEditingController();
    final teleponController = TextEditingController();
    final alamatController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Tambah Anggota', style: TextStyle(color: _C.navy, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaController,
                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap*', 
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: teleponController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Nomor Telepon (Opsional)', 
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: alamatController,
                  decoration: InputDecoration(
                    labelText: 'Alamat (Opsional)', 
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _C.navy, 
                foregroundColor: Colors.white, 
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                if (namaController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama wajib diisi!')));
                  return;
                }

                try {
                  // Membentuk Data Transfer Object (DTO)
                  final anggotaBaru = AnggotaModel(
                    nama: namaController.text.trim(),
                    nomorTelepon: teleponController.text.isNotEmpty ? teleponController.text.trim() : null,
                    alamat: alamatController.text.isNotEmpty ? alamatController.text.trim() : null,
                    statusAktif: true,
                  );

                  // Memanggil operasi Create ke Supabase
                  await ref.read(anggotaRepositoryProvider).tambahAnggota(anggotaBaru);
                  
                  // Invalidate cache Riverpod agar UI otomatis me-refresh list anggota
                  ref.invalidate(daftarAnggotaProvider);

                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Anggota berhasil ditambahkan!')));
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menambah anggota: $e')));
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  void _tampilDialogHapusAnggota(BuildContext context, AnggotaModel anggota) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Hapus Anggota', style: TextStyle(color: _C.navy, fontWeight: FontWeight.bold)),
          content: Text('Apakah Anda yakin ingin menghapus "${anggota.nama}"? Histori kas tidak akan terhapus, namun nama anggota akan dikosongkan pada transaksi terkait.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: const Text('Batal', style: TextStyle(color: _C.textSecondary))
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _C.danger,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                if (anggota.id == null) return;
                try {
                  await ref.read(anggotaRepositoryProvider).hapusAnggota(anggota.id!);
                  ref.invalidate(daftarAnggotaProvider);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${anggota.nama} berhasil dihapus')));
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
                }
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  void _tampilDialogDetailTagihan(BuildContext context, AnggotaModel anggota) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        // Consumer memantau data tunggakan spesifik per anggota secara real-time
        return Consumer(
          builder: (context, ref, child) {
            final tunggakanAsync = ref.watch(tunggakanAnggotaProvider(anggota.id!));

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(anggota.nama, style: const TextStyle(color: _C.navy, fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: double.maxFinite,
                child: tunggakanAsync.when(
                  loading: () => const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: _C.navy))),
                  error: (err, stack) => Text('Error: $err'),
                  data: (listTunggakan) {
                    if (listTunggakan.isEmpty) {
                      return const Text('Anggota ini tidak memiliki tunggakan dedosan.', style: TextStyle(color: _C.success));
                    }

                    final totalTunggakan = listTunggakan.fold<double>(0, (sum, item) => sum + item.nominal);

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: listTunggakan.length,
                            itemBuilder: (context, i) {
                              final trx = listTunggakan[i];
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(trx.keterangan ?? 'Dedosan', style: const TextStyle(fontSize: 14)),
                                subtitle: Text('Rp ${_formatRupiah(trx.nominal)}', style: const TextStyle(color: _C.danger, fontWeight: FontWeight.bold)),
                                trailing: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _C.navy,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  onPressed: () async {
                                    try {
                                      // Eksekusi mutasi pelunasan ke Supabase
                                      await ref.read(transaksiRepositoryProvider).lunasiDedosan(trx.id!);
                                      
                                      // Segarkan data secara otomatis di semua halaman
                                      ref.invalidate(tunggakanAnggotaProvider(anggota.id!));
                                      ref.invalidate(daftarTransaksiProvider);
                                      
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${trx.keterangan} berhasil dilunasi!')));
                                      }
                                    } catch (e) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
                                    }
                                  },
                                  child: const Text('Bayar', style: TextStyle(fontSize: 12)),
                                ),
                              );
                            },
                          ),
                        ),
                        const Divider(height: 24, thickness: 1),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Tunggakan:', style: TextStyle(fontWeight: FontWeight.w600, color: _C.textPrimary)),
                            Text('Rp ${_formatRupiah(totalTunggakan)}', style: const TextStyle(fontWeight: FontWeight.bold, color: _C.danger, fontSize: 16)),
                          ],
                        )
                      ],
                    );
                  },
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup', style: TextStyle(color: _C.textSecondary))),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Memantau provider data anggota dari Supabase
    final dataAnggotaAsync = ref.watch(daftarAnggotaProvider);

    // Menghitung total data secara reaktif untuk ditampilkan di UI atas
    final int totalAnggota = dataAnggotaAsync.maybeWhen(
      data: (list) => list.where((a) => a.nama.toLowerCase().contains(_searchQuery.toLowerCase())).length,
      orElse: () => 0,
    );

    return Scaffold(
      backgroundColor: _C.background,
      appBar: AppBar(
        backgroundColor: _C.background,
        elevation: 0,
        title: const Text('Anggota', style: TextStyle(fontWeight: FontWeight.w700, color: _C.textPrimary, fontSize: 20)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: _C.navy),
            onPressed: () => _tampilFormTambahAnggota(context),
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Anggota', style: TextStyle(color: _C.textSecondary, fontSize: 12.5)),
                    Text('$totalAnggota orang', style: const TextStyle(fontWeight: FontWeight.w700, color: _C.navy, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: _cariAnggota, 
                  decoration: InputDecoration(
                    hintText: 'Cari nama anggota...',
                    hintStyle: const TextStyle(color: _C.textMuted, fontSize: 13.5),
                    prefixIcon: const Icon(Icons.search, color: _C.textSecondary, size: 20),
                    filled: true,
                    fillColor: const Color(0xFFFAFAFA),
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _C.divider)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _C.divider)),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: dataAnggotaAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: _C.navy)),
              error: (err, stack) => Center(child: Text('Terjadi kesalahan: $err')),
              data: (listAnggota) {
                // Melakukan filter data riil berdasarkan inputan pencarian
                final anggotaTerfilter = listAnggota.where((item) => 
                  item.nama.toLowerCase().contains(_searchQuery.toLowerCase())
                ).toList();

                if (anggotaTerfilter.isEmpty) {
                  return const Center(child: Text('Data anggota tidak ditemukan.', style: TextStyle(color: _C.textSecondary)));
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  itemCount: anggotaTerfilter.length,
                  separatorBuilder: (context, index) => Container(height: 1, color: _C.divider),
                  itemBuilder: (context, index) {
                    final anggota = anggotaTerfilter[index];
                    
                    // Menarik data tunggakan spesifik untuk anggota
                    final tunggakanAsync = ref.watch(tunggakanAnggotaProvider(anggota.id!));

                    // Mengalkulasi total jika data berhasil dimuat, set 0 jika masih loading/kosong
                    final double totalTunggakan = tunggakanAsync.maybeWhen(
                      data: (list) => list.fold<double>(0, (sum, item) => sum + item.nominal),
                      orElse: () => 0,
                    );

                    final bool isLunas = totalTunggakan == 0;

                    return InkWell(
                      onTap: () => _tampilDialogDetailTagihan(context, anggota),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: _C.navy.withOpacity(0.07),
                              child: Text(
                                anggota.nama.isNotEmpty ? anggota.nama[0].toUpperCase() : '?', 
                                style: const TextStyle(color: _C.navy, fontWeight: FontWeight.w700)
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(anggota.nama, style: const TextStyle(fontWeight: FontWeight.w600, color: _C.textPrimary, fontSize: 14.5)),
                                  const SizedBox(height: 2),
                                  // Menampilkan 8 karakter pertama dari UUID Supabase
                                  Text('ID: ${anggota.id?.substring(0, 8) ?? '-'}', style: const TextStyle(fontSize: 12, color: _C.textMuted)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  isLunas ? 'Lunas' : 'Nunggak',
                                  style: TextStyle(color: isLunas ? _C.success : _C.danger, fontWeight: FontWeight.w700, fontSize: 12),
                                ),
                                if (!isLunas) ...[
                                  const SizedBox(height: 2),
                                  Text('Rp ${_formatRupiah(totalTunggakan)}', style: const TextStyle(fontSize: 11.5, color: _C.textMuted)),
                                ],
                              ],
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: _C.danger, size: 20),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () => _tampilDialogHapusAnggota(context, anggota),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
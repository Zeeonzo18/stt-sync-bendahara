import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../controllers/anggota_controllers.dart';
import '../controllers/transaksi_controllers.dart';
import '../models/transaksi_model.dart';
import '../utils/app_colors.dart';
import '../widgets/dashboard_widgets.dart';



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
  return DateFormat('dd MMM yyyy').format(date);
}

class TabBeranda extends ConsumerStatefulWidget {
  final Function(int) onNavigate;

  const TabBeranda({Key? key, required this.onNavigate}) : super(key: key);

  @override
  ConsumerState<TabBeranda> createState() => _TabBerandaState();
}

class _TabBerandaState extends ConsumerState<TabBeranda> {
  void _tampilFormTransaksi(BuildContext context, String tipe) {
    final judulController = TextEditingController();
    final nominalController = TextEditingController();
    final isPemasukan = tipe == 'Pemasukan';
    final warnaTema = isPemasukan ? AppColors.success : AppColors.danger;

    File? buktiFoto;
    final ImagePicker picker = ImagePicker();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: warnaTema,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Catat $tipe',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: judulController,
                      decoration: fieldDecoration(
                        label: 'Judul $tipe',
                        hint: isPemasukan
                            ? 'Misal: Bantuan Desa'
                            : 'Misal: Beli Konsumsi',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nominalController,
                      keyboardType: TextInputType.number,
                      decoration: fieldDecoration(
                        label: 'Nominal (Rp)',
                        hint: 'Misal: 50000',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Bukti Transaksi (Opsional)',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          builder: (BuildContext bottomSheetContext) {
                            return SafeArea(
                              child: Wrap(
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Text(
                                      'Pilih Sumber Foto',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.camera_alt_outlined,
                                      color: AppColors.navy,
                                    ),
                                    title: const Text('Ambil dari Kamera'),
                                    onTap: () async {
                                      Navigator.pop(bottomSheetContext);
                                      final XFile? gambar = await picker
                                          .pickImage(
                                            source: ImageSource.camera,
                                            imageQuality: 70,
                                          );
                                      if (gambar != null) {
                                        setStateDialog(
                                          () => buktiFoto = File(gambar.path),
                                        );
                                      }
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.photo_library_outlined,
                                      color: AppColors.navy,
                                    ),
                                    title: const Text('Upload dari Galeri'),
                                    onTap: () async {
                                      Navigator.pop(bottomSheetContext);
                                      final XFile? gambar = await picker
                                          .pickImage(
                                            source: ImageSource.gallery,
                                            imageQuality: 70,
                                          );
                                      if (gambar != null) {
                                        setStateDialog(
                                          () => buktiFoto = File(gambar.path),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                      child: Container(
                        height: 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFAFA),
                          border: Border.all(color: AppColors.divider),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: buktiFoto == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.add_a_photo_outlined,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Ketuk untuk upload bukti',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.file(
                                  buktiFoto!,
                                  fit: BoxFit.cover,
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    if (judulController.text.isEmpty ||
                        nominalController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Isi judul dan nominal!')),
                      );
                      return;
                    }

                    try {
                      final trx = TransaksiModel(
                        jenisTransaksi: isPemasukan
                            ? 'kas_masuk'
                            : 'kas_keluar',
                        nominal: double.parse(nominalController.text),
                        keterangan: judulController.text,
                        tanggalTransaksi: DateTime.now(),
                      );

                      await ref
                          .read(transaksiControllerProvider)
                          .tambahTransaksiTunggal(trx);

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Data $tipe berhasil disimpan!'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal menyimpan: $e')),
                      );
                    }
                  },
                  child: const Text(
                    'Simpan',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _tampilFormKegiatan(BuildContext context) {
    final kegiatanController = TextEditingController();
    final nominalController = TextEditingController();
    DateTime? tanggalPilih;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Input Kegiatan & Dedosan',
                style: TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tagihan dedosan ini akan otomatis masuk ke daftar tagihan (ID) seluruh anggota secara serentak.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: kegiatanController,
                      decoration: fieldDecoration(
                        label: 'Nama Kegiatan',
                        hint: 'Misal: Rapat Pleno',
                      ).copyWith(isDense: true),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nominalController,
                      keyboardType: TextInputType.number,
                      decoration: fieldDecoration(
                        label: 'Nominal Tagihan (Rp)',
                        hint: 'Misal: 15000',
                      ).copyWith(isDense: true),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.divider),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              tanggalPilih == null
                                  ? 'Belum pilih tanggal'
                                  : DateFormat(
                                      'dd MMM yyyy',
                                    ).format(tanggalPilih!),
                              style: TextStyle(
                                color: tanggalPilih == null
                                    ? AppColors.textSecondary
                                    : AppColors.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.calendar_today, size: 16),
                            label: const Text('Kalender'),
                            onPressed: () async {
                              final pickedDate = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2024),
                                lastDate: DateTime(2030),
                              );
                              if (pickedDate != null) {
                                setStateDialog(() => tanggalPilih = pickedDate);
                              }
                            },
                          ),
                        ],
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    if (kegiatanController.text.isEmpty ||
                        nominalController.text.isEmpty ||
                        tanggalPilih == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Lengkapi semua data!')),
                      );
                      return;
                    }

                    final listAnggota =
                        ref.read(daftarAnggotaProvider).valueOrNull ?? [];
                    if (listAnggota.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Belum ada data anggota untuk disebar tagihan.',
                          ),
                        ),
                      );
                      return;
                    }

                    try {
                      await ref
                          .read(transaksiControllerProvider)
                          .sebarDedosan(
                            kegiatanController.text,
                            double.parse(nominalController.text),
                            tanggalPilih!,
                            listAnggota,
                          );

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Tagihan "${kegiatanController.text}" berhasil disebar ke ${listAnggota.length} anggota!',
                            ),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal menyebar tagihan: $e')),
                      );
                    }
                  },
                  child: const Text('Kirim Tagihan'),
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
    final asyncTransaksi = ref.watch(daftarTransaksiProvider);
    final asyncAnggota = ref.watch(daftarAnggotaProvider);

    // Computed state
    final saldoData = ref.watch(saldoDashboardProvider);
    final totalAnggota = asyncAnggota.valueOrNull?.length ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'STT Sync',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            fontSize: 20,
          ),
        ),
      ),
      body: asyncTransaksi.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.navy),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: AppColors.danger,
                  size: 40,
                ),
                const SizedBox(height: 10),
                Text('Gagal memuat data: $error', textAlign: TextAlign.center),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(daftarTransaksiProvider);
                    ref.invalidate(daftarAnggotaProvider);
                  },
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
        data: (listTransaksi) {
          final transaksiTerbaru = listTransaksi.take(3).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SALDO KAS AKTIF',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Rp ${_formatRupiah(saldoData.saldoKas)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          HeroStat(label: 'Anggota', val: '$totalAnggota'),
                          const SizedBox(width: 28),
                          HeroStat(
                            label: 'Total Kas Masuk',
                            val: 'Rp ${_formatRupiah(saldoData.totalMasuk)}',
                          ),
                          const SizedBox(width: 28),
                          HeroStat(
                            label: 'Total Kas Keluar',
                            val: 'Rp ${_formatRupiah(saldoData.totalKeluar)}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Container(
                        height: 1,
                        color: Colors.white.withOpacity(0.1),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Icon(
                            Icons.circle,
                            size: 6,
                            color: Color(0xFFE0AE55),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Piutang Dedosan',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12.5,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Rp ${_formatRupiah(saldoData.piutangDedosan)}',
                            style: const TextStyle(
                              color: Color(0xFFE0AE55),
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      QuickAction(
                        icon: Icons.arrow_downward_rounded,
                        label: 'Catat\nMasuk',
                        onTap: () => _tampilFormTransaksi(context, 'Pemasukan'),
                      ),
                      Container(width: 1, height: 40, color: AppColors.divider),
                      QuickAction(
                        icon: Icons.arrow_upward_rounded,
                        label: 'Catat\nKeluar',
                        onTap: () =>
                            _tampilFormTransaksi(context, 'Pengeluaran'),
                      ),
                      Container(width: 1, height: 40, color: AppColors.divider),
                      QuickAction(
                        icon: Icons.campaign_outlined,
                        label: 'Input\nKegiatan',
                        onTap: () => _tampilFormKegiatan(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'AKTIVITAS TRANSAKSI TERBARU',
                      style: TextStyle(
                        fontSize: 11.5,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => widget.onNavigate(
                        2,
                      ), // 2 adalah indeks TabKas di BottomNav pada umumnya
                      child: const Text(
                        'Lihat semua',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.navy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (transaksiTerbaru.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Center(
                      child: Text(
                        'Belum ada transaksi',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ...List.generate(transaksiTerbaru.length, (index) {
                  final trx = transaksiTerbaru[index];
                  final isLast = index == transaksiTerbaru.length - 1;
                  final isMasuk =
                      trx.jenisTransaksi == 'kas_masuk' ||
                      (trx.jenisTransaksi == 'dedosan' &&
                          trx.statusPembayaran == 'lunas');
                  final isDedosanNunggak =
                      trx.jenisTransaksi == 'dedosan' &&
                      trx.statusPembayaran == 'belum_lunas';

                  Color textColor = isMasuk
                      ? AppColors.success
                      : (isDedosanNunggak
                            ? const Color(0xFFE0AE55)
                            : AppColors.danger);
                  String sign = isMasuk ? '+' : (isDedosanNunggak ? '' : '-');

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    trx.keterangan ?? '-',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    _formatTanggal(trx.tanggalTransaksi),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '$sign Rp ${_formatRupiah(trx.nominal)}',
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isLast)
                        Container(height: 1, color: AppColors.divider),
                    ],
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}

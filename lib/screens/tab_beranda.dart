import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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

InputDecoration _fieldDecoration({required String label, required String hint}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _C.divider),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _C.navy, width: 1.5),
    ),
  );
}

class TabBeranda extends StatefulWidget {
  final Function(int) onNavigate;

  const TabBeranda({Key? key, required this.onNavigate}) : super(key: key);

  @override
  State<TabBeranda> createState() => _TabBerandaState();
}

class _TabBerandaState extends State<TabBeranda> {
  final List<Map<String, dynamic>> _listKegiatan = [
    {'nama': 'Rapat Persiapan 17-an', 'tanggal': '12/08/2026', 'tagihan': 15000},
    {'nama': 'Gotong Royong Pura', 'tanggal': '01/08/2026', 'tagihan': 20000},
    {'nama': 'Piodalan', 'tanggal': '20/07/2026', 'tagihan': 50000},
    {'nama': 'Kegiatan Lama', 'tanggal': '10/07/2026', 'tagihan': 10000},
  ];

  void _tampilFormTransaksi(BuildContext context, String tipe) {
    final judulController = TextEditingController();
    final nominalController = TextEditingController();
    final isPemasukan = tipe == 'Pemasukan';
    final warnaTema = isPemasukan ? _C.success : _C.danger;

    File? _buktiFoto;
    final ImagePicker _picker = ImagePicker();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: warnaTema, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Catat $tipe',
                    style: const TextStyle(color: _C.textPrimary, fontWeight: FontWeight.w700, fontSize: 17),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: judulController,
                      decoration: _fieldDecoration(
                        label: 'Judul $tipe',
                        hint: isPemasukan ? 'Misal: Bantuan Desa' : 'Misal: Beli Konsumsi',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nominalController,
                      keyboardType: TextInputType.number,
                      decoration: _fieldDecoration(label: 'Nominal (Rp)', hint: 'Misal: 50000'),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Bukti Transaksi (Opsional)', style: TextStyle(fontSize: 12, color: _C.textSecondary)),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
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
                                      final XFile? gambar = await _picker.pickImage(source: ImageSource.camera, imageQuality: 70);
                                      if (gambar != null) setStateDialog(() => _buktiFoto = File(gambar.path));
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.photo_library_outlined, color: _C.navy),
                                    title: const Text('Upload dari Galeri'),
                                    onTap: () async {
                                      Navigator.pop(bottomSheetContext);
                                      final XFile? gambar = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
                                      if (gambar != null) setStateDialog(() => _buktiFoto = File(gambar.path));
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
                          border: Border.all(color: _C.divider),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: _buktiFoto == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo_outlined, color: _C.textSecondary),
                                  const SizedBox(height: 4),
                                  Text('Ketuk untuk upload bukti', style: TextStyle(color: _C.textSecondary, fontSize: 12)),
                                ],
                              )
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
                  onPressed: () {
                    if (judulController.text.isEmpty || nominalController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Isi judul dan nominal!')));
                      return;
                    }
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Data $tipe & Bukti Foto berhasil disimpan!'), backgroundColor: _C.success),
                    );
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

  void _tampilFormKegiatan(BuildContext context) {
    final kegiatanController = TextEditingController();
    final nominalController = TextEditingController();
    DateTime? _tanggalPilih;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Input Kegiatan & Dedosan', style: TextStyle(color: _C.navy, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tagihan dedosan ini akan otomatis masuk ke daftar tagihan (ID) seluruh anggota secara serentak.',
                      style: TextStyle(fontSize: 12, color: _C.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: kegiatanController,
                      decoration: _fieldDecoration(label: 'Nama Kegiatan', hint: 'Misal: Rapat Pleno').copyWith(isDense: true),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nominalController,
                      keyboardType: TextInputType.number,
                      decoration: _fieldDecoration(label: 'Nominal Tagihan (Rp)', hint: 'Misal: 15000').copyWith(isDense: true),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(border: Border.all(color: _C.divider), borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _tanggalPilih == null ? 'Belum pilih tanggal' : '${_tanggalPilih!.day}/${_tanggalPilih!.month}/${_tanggalPilih!.year}',
                              style: TextStyle(color: _tanggalPilih == null ? _C.textSecondary : _C.textPrimary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.calendar_today, size: 16),
                            label: const Text('Kalender'),
                            onPressed: () async {
                              final pickedDate = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2024), lastDate: DateTime(2030));
                              if (pickedDate != null) setStateDialog(() => _tanggalPilih = pickedDate);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: _C.navy, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: () {
                    if (kegiatanController.text.isEmpty || nominalController.text.isEmpty || _tanggalPilih == null) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lengkapi semua data!')));
                      return;
                    }
                    setState(() {
                      _listKegiatan.insert(0, {
                        'nama': kegiatanController.text,
                        'tanggal': '${_tanggalPilih!.day}/${_tanggalPilih!.month}/${_tanggalPilih!.year}',
                        'tagihan': int.parse(nominalController.text),
                      });
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Tagihan "${kegiatanController.text}" berhasil disebar!'), backgroundColor: _C.success),
                    );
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

  Widget _heroStat(String label, String val, {Color? valColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(val, style: TextStyle(color: valColor ?? Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }

  Widget _quickAction(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Icon(icon, color: _C.navy, size: 22),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: _C.textPrimary, height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final _kegiatanTampil = _listKegiatan.take(3).toList();

    return Scaffold(
      backgroundColor: _C.background,
      appBar: AppBar(
        backgroundColor: _C.background,
        elevation: 0,
        title: const Text('Beranda', style: TextStyle(fontWeight: FontWeight.w700, color: _C.textPrimary, fontSize: 20)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
              decoration: BoxDecoration(color: _C.navy, borderRadius: BorderRadius.circular(28)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('SALDO KAS AKTIF', style: TextStyle(color: Colors.white38, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  const Text('Rp 3.450.000', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w700, letterSpacing: -1)),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      _heroStat('Anggota', '45'),
                      const SizedBox(width: 28),
                      _heroStat('Masuk', 'Rp 500K'),
                      const SizedBox(width: 28),
                      _heroStat('Keluar', 'Rp 150K'),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(height: 1, color: Colors.white.withOpacity(0.1)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.circle, size: 6, color: Color(0xFFE0AE55)),
                      const SizedBox(width: 8),
                      const Text('Piutang Dedosan', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
                      const Spacer(),
                      const Text('Rp 450.000', style: TextStyle(color: Color(0xFFE0AE55), fontWeight: FontWeight.w700, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(border: Border.all(color: _C.divider), borderRadius: BorderRadius.circular(18)),
              child: Row(
                children: [
                  _quickAction(Icons.arrow_downward_rounded, 'Catat\nMasuk', () => _tampilFormTransaksi(context, 'Pemasukan')),
                  Container(width: 1, height: 40, color: _C.divider),
                  _quickAction(Icons.arrow_upward_rounded, 'Catat\nKeluar', () => _tampilFormTransaksi(context, 'Pengeluaran')),
                  Container(width: 1, height: 40, color: _C.divider),
                  _quickAction(Icons.campaign_outlined, 'Input\nKegiatan', () => _tampilFormKegiatan(context)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('RIWAYAT KEGIATAN', style: TextStyle(fontSize: 11.5, letterSpacing: 1, fontWeight: FontWeight.w600, color: _C.textSecondary)),
                GestureDetector(
                  onTap: () => widget.onNavigate(3),
                  child: const Text('Lihat semua', style: TextStyle(fontSize: 12.5, color: _C.navy, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ...List.generate(_kegiatanTampil.length, (index) {
              final kegiatan = _kegiatanTampil[index];
              final isLast = index == _kegiatanTampil.length - 1;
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
                              Text(kegiatan['nama'], style: const TextStyle(fontWeight: FontWeight.w600, color: _C.textPrimary, fontSize: 14.5)),
                              const SizedBox(height: 3),
                              Text(kegiatan['tanggal'], style: const TextStyle(fontSize: 12, color: _C.textMuted)),
                            ],
                          ),
                        ),
                        Text('Rp ${_formatRupiah(kegiatan['tagihan'])}', style: const TextStyle(color: _C.danger, fontWeight: FontWeight.w700, fontSize: 13.5)),
                      ],
                    ),
                  ),
                  if (!isLast) Container(height: 1, color: _C.divider),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
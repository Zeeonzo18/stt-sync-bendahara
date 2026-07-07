import 'package:flutter/material.dart';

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

class TabDokumentasi extends StatefulWidget {
  const TabDokumentasi({Key? key}) : super(key: key);

  @override
  State<TabDokumentasi> createState() => _TabDokumentasiState();
}

class _TabDokumentasiState extends State<TabDokumentasi> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _listArsip = [
    {'judul': 'Nota Beli Spanduk', 'tanggal': '28 Jun 2026', 'jenis': 'Pengeluaran'},
    {'judul': 'Bukti Transfer Dana Desa', 'tanggal': '02 Jul 2026', 'jenis': 'Pemasukan'},
    {'judul': 'Nota Konsumsi Rapat', 'tanggal': '06 Jul 2026', 'jenis': 'Pengeluaran'},
  ];

  final List<Map<String, dynamic>> _listKegiatan = [
    {'nama': 'Rapat Pleno 1', 'tanggal': '12/08/2026', 'tagihan': 15000},
    {'nama': 'Gotong Royong', 'tanggal': '01/08/2026', 'tagihan': 20000},
    {'nama': 'Piodalan Pura', 'tanggal': '20/07/2026', 'tagihan': 50000},
    {'nama': 'Kegiatan Lama', 'tanggal': '10/07/2026', 'tagihan': 10000},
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
                      decoration: InputDecoration(labelText: 'Nama Kegiatan', hintText: 'Misal: Rapat Pleno', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), isDense: true),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nominalController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: 'Nominal Tagihan (Rp)', hintText: 'Misal: 15000', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), isDense: true),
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
                  child: const Text('Kirim Tagihan', style: TextStyle(fontWeight: FontWeight.bold)),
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
          ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            itemCount: _listKegiatan.length,
            separatorBuilder: (context, index) => Container(height: 1, color: _C.divider),
            itemBuilder: (context, index) {
              final k = _listKegiatan[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    const Icon(Icons.event_outlined, color: _C.navy, size: 20),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(k['nama'], style: const TextStyle(fontWeight: FontWeight.w600, color: _C.textPrimary, fontSize: 14.5)),
                          const SizedBox(height: 2),
                          Text('Pelaksanaan: ${k['tanggal']}', style: const TextStyle(fontSize: 12, color: _C.textMuted)),
                        ],
                      ),
                    ),
                    Text('Rp ${_formatRupiah(k['tagihan'])}', style: const TextStyle(fontWeight: FontWeight.w700, color: _C.textPrimary, fontSize: 13)),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: _tabController.index == 1
          ? FloatingActionButton.extended(
              onPressed: () => _tampilFormKegiatan(context),
              backgroundColor: _C.navy,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Input Kegiatan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            )
          : null,
    );
  }
}
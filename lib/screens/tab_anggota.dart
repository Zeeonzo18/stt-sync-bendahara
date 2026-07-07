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

class TabAnggota extends StatefulWidget {
  const TabAnggota({Key? key}) : super(key: key);

  @override
  State<TabAnggota> createState() => _TabAnggotaState();
}

class _TabAnggotaState extends State<TabAnggota> {
  final List<Map<String, dynamic>> _daftarAnggota = [
    {
      'nama': 'Aditya (Ketua)',
      'id': 'STT-001',
      'tagihan': [
        {'nama_tagihan': 'Kas Bulan Juni', 'nominal': 10000, 'is_lunas': true},
      ],
    },
    {
      'nama': 'Budi Santoso',
      'id': 'STT-002',
      'tagihan': [
        {'nama_tagihan': 'Kas Bulan Juni', 'nominal': 10000, 'is_lunas': false, 'is_selected': false},
        {'nama_tagihan': 'Dedosan Rapat Banjar', 'nominal': 15000, 'is_lunas': false, 'is_selected': false},
      ],
    },
    {
      'nama': 'Dewi Lestari',
      'id': 'STT-004',
      'tagihan': [
        {'nama_tagihan': 'Dedosan Gotong Royong', 'nominal': 25000, 'is_lunas': false, 'is_selected': false},
      ],
    },
  ];

  List<Map<String, dynamic>> _anggotaTerfilter = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _anggotaTerfilter = _daftarAnggota;
  }

  void _cariAnggota(String query) {
    setState(() {
      _anggotaTerfilter =
          _daftarAnggota.where((item) => item['nama']!.toLowerCase().contains(query.toLowerCase())).toList();
    });
  }

  int _hitungTotalTunggakan(List tagihanList) {
    int total = 0;
    for (var t in tagihanList) {
      if (t['is_lunas'] == false) total += (t['nominal'] as int);
    }
    return total;
  }

  void _tampilDialogDetailTagihan(Map<String, dynamic> anggota) {
    final List tagihanList = anggota['tagihan'];
    int totalTunggakan = _hitungTotalTunggakan(tagihanList);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(anggota['nama']),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (totalTunggakan == 0)
                      const Text('Anggota ini tidak memiliki tunggakan.', style: TextStyle(color: _C.success))
                    else
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: tagihanList.length,
                          itemBuilder: (context, i) {
                            final item = tagihanList[i];
                            if (item['is_lunas']) return const SizedBox.shrink();
                            return CheckboxListTile(
                              activeColor: _C.navy,
                              title: Text(item['nama_tagihan']),
                              subtitle: Text('Rp ${_formatRupiah(item['nominal'])}'),
                              value: item['is_selected'] ?? false,
                              onChanged: (bool? value) => setStateDialog(() => item['is_selected'] = value),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                if (totalTunggakan > 0)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: _C.navy, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: () {
                      setState(() {
                        for (var t in tagihanList) {
                          if (t['is_selected'] == true) {
                            t['is_lunas'] = true;
                            t['is_selected'] = false;
                          }
                        }
                      });
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pembayaran dicatat!')));
                    },
                    child: const Text('Simpan Bayar'),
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
        title: const Text('Anggota', style: TextStyle(fontWeight: FontWeight.w700, color: _C.textPrimary, fontSize: 20)),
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
                    Text('${_anggotaTerfilter.length} orang', style: const TextStyle(fontWeight: FontWeight.w700, color: _C.navy, fontSize: 13)),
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
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              itemCount: _anggotaTerfilter.length,
              separatorBuilder: (context, index) => Container(height: 1, color: _C.divider),
              itemBuilder: (context, index) {
                final anggota = _anggotaTerfilter[index];
                final totalTunggakan = _hitungTotalTunggakan(anggota['tagihan']);
                final bool isLunas = totalTunggakan == 0;

                return InkWell(
                  onTap: () => _tampilDialogDetailTagihan(anggota),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: _C.navy.withOpacity(0.07),
                          child: Text(anggota['nama'][0], style: const TextStyle(color: _C.navy, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(anggota['nama'], style: const TextStyle(fontWeight: FontWeight.w600, color: _C.textPrimary, fontSize: 14.5)),
                              const SizedBox(height: 2),
                              Text('ID: ${anggota['id']}', style: const TextStyle(fontSize: 12, color: _C.textMuted)),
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
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/transaksi_repository.dart';
import '../models/transaksi_model.dart';

// 1. Provider untuk mendistribusikan instance TransaksiRepository
final transaksiRepositoryProvider = Provider<TransaksiRepository>((ref) {
  return TransaksiRepository();
});

// 2. Provider untuk memuat seluruh transaksi di Halaman Buku Kas
final daftarTransaksiProvider = FutureProvider<List<TransaksiModel>>((ref) async {
  final repository = ref.read(transaksiRepositoryProvider);
  return await repository.getSemuaTransaksi();
});

// 3. Provider Family: Berfungsi seperti fungsi berparameter. 
// Digunakan di ListView anggota untuk melacak tunggakan spesifik per orang.
final tunggakanAnggotaProvider = FutureProvider.family<List<TransaksiModel>, String>((ref, anggotaId) async {
  final repository = ref.read(transaksiRepositoryProvider);
  return await repository.getTunggakanByAnggota(anggotaId);
});

// Model untuk menampung hasil komputasi saldo
class SaldoDashboard {
  final double totalMasuk;
  final double totalKeluar;
  final double piutangDedosan;
  final double saldoKas;

  SaldoDashboard({
    required this.totalMasuk,
    required this.totalKeluar,
    required this.piutangDedosan,
    required this.saldoKas,
  });
}

// 4. Provider untuk menghitung saldo secara otomatis
final saldoDashboardProvider = Provider<SaldoDashboard>((ref) {
  final listTransaksi = ref.watch(daftarTransaksiProvider).valueOrNull ?? [];
  
  double totalMasuk = 0;
  double totalKeluar = 0;
  double piutangDedosan = 0;

  for (var t in listTransaksi) {
    if (t.jenisTransaksi == 'kas_masuk' ||
        (t.jenisTransaksi == 'dedosan' && t.statusPembayaran == 'lunas')) {
      totalMasuk += t.nominal;
    } else if (t.jenisTransaksi == 'kas_keluar') {
      totalKeluar += t.nominal;
    } else if (t.jenisTransaksi == 'dedosan' && t.statusPembayaran == 'belum_lunas') {
      piutangDedosan += t.nominal;
    }
  }

  return SaldoDashboard(
    totalMasuk: totalMasuk,
    totalKeluar: totalKeluar,
    piutangDedosan: piutangDedosan,
    saldoKas: totalMasuk - totalKeluar,
  );
});

// 5. Controller Service untuk menangani logika bisnis transaksi
class TransaksiControllerService {
  final Ref ref;
  TransaksiControllerService(this.ref);

  Future<void> tambahTransaksiTunggal(TransaksiModel trx) async {
    await ref.read(transaksiRepositoryProvider).tambahTransaksi(trx);
    ref.invalidate(daftarTransaksiProvider);
  }

  Future<void> sebarDedosan(String namaKegiatan, double nominal, DateTime tanggalPilih, List<dynamic> listAnggota) async {
    List<TransaksiModel> listTrx = [];
    for (var anggota in listAnggota) {
      listTrx.add(TransaksiModel(
        anggotaId: anggota.id,
        jenisTransaksi: 'dedosan',
        nominal: nominal,
        keterangan: 'Dedosan: $namaKegiatan',
        statusPembayaran: 'belum_lunas',
        tanggalTransaksi: tanggalPilih,
      ));
    }
    await ref.read(transaksiRepositoryProvider).tambahBanyakTransaksi(listTrx);
    ref.invalidate(daftarTransaksiProvider);
  }
}

final transaksiControllerProvider = Provider<TransaksiControllerService>((ref) {
  return TransaksiControllerService(ref);
});
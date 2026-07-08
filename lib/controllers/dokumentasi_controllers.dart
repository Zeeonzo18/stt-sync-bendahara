import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/dokumentasi_repository.dart';
import '../models/dokumentasi_model.dart';

// Provider untuk instance Repository
final dokumentasiRepositoryProvider = Provider<DokumentasiRepository>((ref) {
  return DokumentasiRepository();
});

// FutureProvider untuk mengambil daftar riwayat kegiatan
final daftarKegiatanProvider = FutureProvider<List<DokumentasiModel>>((ref) async {
  final repository = ref.read(dokumentasiRepositoryProvider);
  return await repository.getKegiatan();
});

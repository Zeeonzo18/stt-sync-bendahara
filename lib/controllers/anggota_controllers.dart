import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/anggota_repository.dart';
import '../models/anggota_model.dart';

// 1. Provider untuk menyediakan instance Repository
final anggotaRepositoryProvider = Provider<AnggotaRepository>((ref) {
  return AnggotaRepository();
});

// 2. FutureProvider untuk mengelola state daftar anggota secara asinkron
final daftarAnggotaProvider = FutureProvider<List<AnggotaModel>>((ref) async {
  final repository = ref.read(anggotaRepositoryProvider);
  return await repository.getAnggota();
});
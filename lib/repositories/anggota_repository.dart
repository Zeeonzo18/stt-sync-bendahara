import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/anggota_model.dart';

class AnggotaRepository {
  final _supabase = Supabase.instance.client;

  // Mengambil daftar anggota
  Future<List<AnggotaModel>> getAnggota() async {
    try {
      // Mengambil data dari tabel 'anggota' dan mengurutkannya berdasarkan nama
      final response = await _supabase.from('anggota').select().order('nama', ascending: true);
      
      // Memetakan data JSON dari Supabase ke dalam List of AnggotaModel (DTO)
      return response.map((data) => AnggotaModel.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Gagal mengambil data anggota: $e');
    }
  }

  // Menambah anggota baru
  Future<void> tambahAnggota(AnggotaModel anggota) async {
    try {
      await _supabase.from('anggota').insert(anggota.toJson());
    } catch (e) {
      throw Exception('Gagal menambah anggota: $e');
    }
  }

  // Menghapus anggota
  Future<void> hapusAnggota(String id) async {
    try {
      await _supabase.from('anggota').delete().eq('id', id);
    } catch (e) {
      throw Exception('Gagal menghapus anggota: $e');
    }
  }
}
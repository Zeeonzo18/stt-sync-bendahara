import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/dokumentasi_model.dart';


class DokumentasiRepository {
  final _supabase = Supabase.instance.client;

  // Mengambil daftar kegiatan
  Future<List<DokumentasiModel>> getKegiatan() async {
    try {
      final response = await _supabase
          .from('dokumentasi')
          .select()
          .order('tanggal_kegiatan', ascending: false);

      return response.map((data) => DokumentasiModel.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Gagal mengambil data kegiatan: $e');
    }
  }

  // Menambah kegiatan baru
  Future<void> tambahKegiatan(DokumentasiModel dokumentasi) async {
    final sw = Stopwatch()..start();
    try {
      await _supabase.from('dokumentasi').insert(dokumentasi.toJson());
      sw.stop();
      print('⏳ [LOG] tambahKegiatan (DB Insert) memakan waktu: ${sw.elapsedMilliseconds} ms');
    } catch (e) {
      sw.stop();
      print('❌ [LOG] tambahKegiatan GAGAL setelah: ${sw.elapsedMilliseconds} ms');
      throw Exception('Gagal menyimpan kegiatan: $e');
    }
  }

  // Upload foto ke Storage Bucket
  Future<String> uploadFoto(File fotoFile) async {
    final swUpload = Stopwatch()..start();
    try {
      final String namaFile = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String path = 'kegiatan/$namaFile';
      
      await _supabase.storage.from('dokumentasi_kegiatan').upload(
        path, 
        fotoFile,
        fileOptions: const FileOptions(contentType: 'image/jpeg'),
      );

      final publicUrl = _supabase.storage.from('dokumentasi_kegiatan').getPublicUrl(path);

      swUpload.stop();
      print('⏳ [LOG] Total uploadFoto selesai dalam: ${swUpload.elapsedMilliseconds} ms');
      
      return publicUrl;
    } catch (e) {
      swUpload.stop();
      print('❌ [LOG] uploadFoto GAGAL setelah: ${swUpload.elapsedMilliseconds} ms');
      throw Exception('Gagal mengupload foto: $e');
    }
  }
}

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaksi_model.dart';


class TransaksiRepository {
  final _supabase = Supabase.instance.client;

  // 1. Mengambil seluruh riwayat transaksi (Untuk Tab Kas)
  Future<List<TransaksiModel>> getSemuaTransaksi() async {
    try {
      final response = await _supabase
          .from('transaksi')
          .select()
          .order('tanggal_transaksi', ascending: false) // Urutkan dari yang terbaru
          .order('created_at', ascending: false);
          
      return response.map((data) => TransaksiModel.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Gagal mengambil data transaksi: $e');
    }
  }

  // 2. Mengambil tunggakan dedosan khusus untuk 1 Anggota
  Future<List<TransaksiModel>> getTunggakanByAnggota(String anggotaId) async {
    try {
      final response = await _supabase
          .from('transaksi')
          .select()
          .eq('anggota_id', anggotaId)
          .eq('jenis_transaksi', 'dedosan')
          .eq('status_pembayaran', 'belum_lunas'); // Hanya ambil yang menunggak
          
      return response.map((data) => TransaksiModel.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Gagal mengambil data tunggakan anggota: $e');
    }
  }

  // 3. Menambahkan transaksi baru (Kas Masuk, Keluar, atau Dedosan)
  Future<void> tambahTransaksi(TransaksiModel transaksi) async {
    try {
      await _supabase.from('transaksi').insert(transaksi.toJson());
    } catch (e) {
      throw Exception('Gagal mencatat transaksi: $e');
    }
  }

  // Batch insert untuk banyak transaksi (misal: sebar dedosan)
  Future<void> tambahBanyakTransaksi(List<TransaksiModel> listTransaksi) async {
    try {
      final data = listTransaksi.map((e) => e.toJson()).toList();
      await _supabase.from('transaksi').insert(data);
    } catch (e) {
      throw Exception('Gagal mencatat banyak transaksi: $e');
    }
  }

  // 4. Memperbarui status dedosan menjadi Lunas (Saat tombol "Simpan Bayar" ditekan)
  Future<void> lunasiDedosan(String transaksiId) async {
    try {
      await _supabase
          .from('transaksi')
          .update({'status_pembayaran': 'lunas'})
          .eq('id', transaksiId);
    } catch (e) {
      throw Exception('Gagal melunasi dedosan: $e');
    }
  }
}
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final _supabase = Supabase.instance.client;

  // Memantau perubahan sesi (Login, Logout, Token Expired)
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  // Mendapatkan data user yang saat ini sedang aktif
  User? get currentUser => _supabase.auth.currentUser;

  // Fungsi Login dengan Nomor Telepon
  Future<void> login(String noTelp, String password) async {
    try {
      // Sanitasi input nomor telepon secara cerdas
      String formattedPhone = noTelp.trim();
      if (formattedPhone.startsWith('0')) {
        formattedPhone = '+62${formattedPhone.substring(1)}';
      } else if (!formattedPhone.startsWith('+')) {
        formattedPhone = '+$formattedPhone'; 
      }

      await _supabase.auth.signInWithPassword(
        phone: formattedPhone,
        password: password,
      );
    } on AuthException catch (e) {
      // Menangkap pesan error spesifik dari Supabase
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Gagal menghubungi server. Periksa koneksi Anda.');
    }
  }

  // Fungsi Logout
  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      throw Exception('Gagal keluar dari sesi: $e');
    }
  }
}
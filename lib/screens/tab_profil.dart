import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/auth_controllers.dart';



class _C {
  static const Color navy = Color(0xFF0A2647);
  static const Color background = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF17202A);
  static const Color textSecondary = Color(0xFF8A8F98);
  static const Color textMuted = Color(0xFFB6BAC2);
  static const Color divider = Color(0xFFEDEEF1);
  static const Color danger = Color(0xFFD75A4A);
}

class TabProfil extends ConsumerStatefulWidget {
  const TabProfil({Key? key}) : super(key: key);

  @override
  ConsumerState<TabProfil> createState() => _TabProfilState();
}

class _TabProfilState extends ConsumerState<TabProfil> {
  File? _fotoProfil;
  final ImagePicker _picker = ImagePicker();

  Future<void> _gantiFotoProfil() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Ganti Foto Profil', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined, color: _C.navy),
                  title: const Text('Ambil dari Kamera'),
                  onTap: () async {
                    Navigator.pop(context);
                    final XFile? gambar = await _picker.pickImage(source: ImageSource.camera);
                    if (gambar != null) setState(() => _fotoProfil = File(gambar.path));
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined, color: _C.navy),
                  title: const Text('Pilih dari Galeri'),
                  onTap: () async {
                    Navigator.pop(context);
                    final XFile? gambar = await _picker.pickImage(source: ImageSource.gallery);
                    if (gambar != null) setState(() => _fotoProfil = File(gambar.path));
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _prosesLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _C.danger, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () async {
              try {
                Navigator.pop(context);
                await ref.read(authRepositoryProvider).logout();
    
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal logout: $e')),
                  );
                }
              }
            },
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.background,
      appBar: AppBar(
        backgroundColor: _C.background,
        elevation: 0,
        title: const Text('Profil', style: TextStyle(fontWeight: FontWeight.w700, color: _C.textPrimary, fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 52,
                  backgroundColor: _C.navy.withOpacity(0.07),
                  backgroundImage: _fotoProfil != null ? FileImage(_fotoProfil!) : null,
                  child: _fotoProfil == null ? const Icon(Icons.person, size: 48, color: _C.navy) : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: InkWell(
                    onTap: _gantiFotoProfil,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(color: _C.navy, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                      child: const Icon(Icons.edit, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('Ni Wayan Risca Yulita Dewi', textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: _C.textPrimary)),
          const SizedBox(height: 6),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(color: _C.navy.withOpacity(0.07), borderRadius: BorderRadius.circular(20)),
              child: const Text('Bendahara STT', style: TextStyle(color: _C.navy, fontWeight: FontWeight.w700, fontSize: 11.5)),
            ),
          ),
          const SizedBox(height: 32),
          _buildMenuOption(Icons.account_circle_outlined, 'Edit Informasi Personal'),
          Container(height: 1, color: _C.divider),
          _buildMenuOption(Icons.security_outlined, 'Ganti Password'),
          Container(height: 1, color: _C.divider),
          _buildMenuOption(Icons.help_outline, 'Bantuan & Masukkan'),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: _C.danger,
                side: BorderSide(color: _C.danger.withOpacity(0.4)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.logout),
              label: const Text('Keluar (Logout)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              onPressed: _prosesLogout,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuOption(IconData icon, String title) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Menu $title belum aktif')));
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: _C.textSecondary, size: 22),
            const SizedBox(width: 16),
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w500, color: _C.textPrimary, fontSize: 14.5))),
            const Icon(Icons.arrow_forward_ios, size: 14, color: _C.textMuted),
          ],
        ),
      ),
    );
  }
}
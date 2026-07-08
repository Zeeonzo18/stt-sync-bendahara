class AnggotaModel {
  final String? id;
  final String nama;
  final String? nomorTelepon;
  final String? alamat;
  final bool statusAktif;

  AnggotaModel({
    this.id,
    required this.nama,
    this.nomorTelepon,
    this.alamat,
    this.statusAktif = true,
  });

  // Factory untuk memetakan data dari Supabase (JSON) ke Object Dart
  factory AnggotaModel.fromJson(Map<String, dynamic> json) {
    return AnggotaModel(
      id: json['id'] as String?,
      nama: json['nama'] as String,
      nomorTelepon: json['nomor_telepon'] as String?,
      alamat: json['alamat'] as String?,
      statusAktif: json['status_aktif'] as bool? ?? true,
    );
  }

  // Method untuk mengirim data dari Dart ke Supabase
  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'nomor_telepon': nomorTelepon,
      'alamat': alamat,
      'status_aktif': statusAktif,
    };
  }
}
class DokumentasiModel {
  final String? id;
  final String namaKegiatan;
  final String tanggalKegiatan;
  final String lokasi;
  final String deskripsi;
  final String fotoUrl;
  final DateTime? createdAt;

  DokumentasiModel({
    this.id,
    required this.namaKegiatan,
    required this.tanggalKegiatan,
    required this.lokasi,
    required this.deskripsi,
    required this.fotoUrl,
    this.createdAt,
  });

  factory DokumentasiModel.fromJson(Map<String, dynamic> json) {
    return DokumentasiModel(
      id: json['id'] as String?,
      namaKegiatan: json['nama_kegiatan'] as String,
      tanggalKegiatan: json['tanggal_kegiatan'] as String,
      lokasi: json['lokasi'] as String,
      deskripsi: json['deskripsi'] as String,
      fotoUrl: json['foto_url'] as String,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama_kegiatan': namaKegiatan,
      'tanggal_kegiatan': tanggalKegiatan,
      'lokasi': lokasi,
      'deskripsi': deskripsi,
      'foto_url': fotoUrl,
    };
  }
}

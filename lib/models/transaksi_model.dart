class TransaksiModel {
  final String? id;
  final String? anggotaId;
  final String jenisTransaksi; // 'kas_masuk', 'kas_keluar', 'dedosan'
  final double nominal;
  final String? keterangan;
  final String? statusPembayaran; // 'lunas', 'belum_lunas'
  final String? buktiTransaksi;
  final DateTime? tanggalTransaksi;

  TransaksiModel({
    this.id,
    this.anggotaId,
    required this.jenisTransaksi,
    required this.nominal,
    this.keterangan,
    this.statusPembayaran,
    this.buktiTransaksi,
    this.tanggalTransaksi,
  });

  factory TransaksiModel.fromJson(Map<String, dynamic> json) {
    return TransaksiModel(
      id: json['id'] as String?,
      anggotaId: json['anggota_id'] as String?,
      jenisTransaksi: json['jenis_transaksi'] as String,
      nominal: (json['nominal'] as num).toDouble(),
      keterangan: json['keterangan'] as String?,
      statusPembayaran: json['status_pembayaran'] as String?,
      buktiTransaksi: json['bukti_transaksi'] as String?,
      tanggalTransaksi: json['tanggal_transaksi'] != null 
          ? DateTime.parse(json['tanggal_transaksi']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'anggota_id': anggotaId,
      'jenis_transaksi': jenisTransaksi,
      'nominal': nominal,
      'keterangan': keterangan,
      'status_pembayaran': statusPembayaran,
      'bukti_transaksi': buktiTransaksi,
      'tanggal_transaksi': tanggalTransaksi?.toIso8601String(),
    };
  }
}
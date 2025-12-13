class Certificate {
  final String kodeUnikHash;
  final String namaPeserta;
  final String namaKegiatan;
  final String tanggalKegiatan;
  final String? juara;
  final String? nomorSertifikat;
  final String? emailPeserta;
  final String? createdAt;

  Certificate({
    required this.kodeUnikHash,
    required this.namaPeserta,
    required this.namaKegiatan,
    required this.tanggalKegiatan,
    this.juara,
    this.nomorSertifikat,
    this.emailPeserta,
    this.createdAt,
  });

  factory Certificate.fromJson(Map<String, dynamic> json) {
    return Certificate(
      kodeUnikHash: json['kode_unik_hash'] ?? json['hash'] ?? '',
      namaPeserta: json['nama_peserta'] ?? json['recipient_name'] ?? '',
      namaKegiatan: json['nama_kegiatan'] ?? json['certificate_name'] ?? '',
      tanggalKegiatan: json['tanggal_kegiatan'] ?? json['issue_date'] ?? '',
      juara: json['juara'],
      nomorSertifikat: json['nomor_sertifikat'],
      emailPeserta: json['email_peserta'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kode_unik_hash': kodeUnikHash,
      'nama_peserta': namaPeserta,
      'nama_kegiatan': namaKegiatan,
      'tanggal_kegiatan': tanggalKegiatan,
      'juara': juara,
      'nomor_sertifikat': nomorSertifikat,
      'email_peserta': emailPeserta,
      'created_at': createdAt,
    };
  }
}

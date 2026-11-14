class Transaksi {
  const Transaksi({
    this.id,
    required this.jenis,
    required this.nominal,
    required this.tanggal,
    this.catatan,
    required this.kategoriId,
    this.createdAt,
  });

  final int? id;
  final String jenis;
  final int nominal;
  final String tanggal;
  final String? catatan;
  final int kategoriId;
  final String? createdAt;

  factory Transaksi.fromMap(Map<String, Object?> map) => Transaksi(
    id: map['id'] as int?,
    jenis: map['jenis'] as String,
    nominal: map['nominal'] as int,
    tanggal: map['tanggal'] as String,
    catatan: map['catatan'] as String?,
    kategoriId: map['kategori_id'] as int,
    createdAt: map['created_at'] as String?,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'jenis': jenis,
    'nominal': nominal,
    'tanggal': tanggal,
    'catatan': catatan,
    'kategori_id': kategoriId,
    if (createdAt != null) 'created_at': createdAt,
  };
}

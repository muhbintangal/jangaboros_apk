class Kategori {
  const Kategori({
    this.id,
    required this.nama,
    required this.jenis,
    required this.ikon,
    required this.warna,
    this.isDefault = false,
    this.isHidden = false,
  });

  final int? id;
  final String nama;
  final String jenis;
  final String ikon;
  final String warna;
  final bool isDefault;
  final bool isHidden;

  factory Kategori.fromMap(Map<String, Object?> map) => Kategori(
    id: map['id'] as int?,
    nama: map['nama'] as String,
    jenis: map['jenis'] as String,
    ikon: map['ikon'] as String,
    warna: map['warna'] as String,
    isDefault: map['is_default'] == 1,
    isHidden: map['is_hidden'] == 1,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'nama': nama,
    'jenis': jenis,
    'ikon': ikon,
    'warna': warna,
    'is_default': isDefault ? 1 : 0,
    'is_hidden': isHidden ? 1 : 0,
  };
}

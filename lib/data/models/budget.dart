class Budget {
  const Budget({
    this.id,
    required this.bulan,
    required this.tahun,
    required this.batas,
  });

  final int? id;
  final int bulan;
  final int tahun;
  final int batas;

  factory Budget.fromMap(Map<String, Object?> map) => Budget(
    id: map['id'] as int?,
    bulan: map['bulan'] as int,
    tahun: map['tahun'] as int,
    batas: map['batas'] as int,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'bulan': bulan,
    'tahun': tahun,
    'batas': batas,
  };
}

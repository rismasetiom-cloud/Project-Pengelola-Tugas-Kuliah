
class Tugas {
  final int? id;
  final int mataKuliahId;
  final String judul;
  final String deskripsi;
  final DateTime tenggat;
  final bool selesai;

  const Tugas(
    this.judul, {
    required this.mataKuliahId,
    required this.tenggat,
    this.id,
    this.deskripsi = '',
    this.selesai = false,
  });

  Tugas ubahStatus() => salin(selesai: !selesai);

  Tugas salin({
    String? judul,
    String? deskripsi,
    int? mataKuliahId,
    DateTime? tenggat,
    bool? selesai,
  }) =>
      Tugas(
        judul ?? this.judul,
        id: id,
        mataKuliahId: mataKuliahId ?? this.mataKuliahId,
        deskripsi: deskripsi ?? this.deskripsi,
        tenggat: tenggat ?? this.tenggat,
        selesai: selesai ?? this.selesai,
      );

  bool terlambatPada(DateTime sekarang) {
    if (selesai) return false;

    final hariTenggat = DateTime(
      tenggat.year,
      tenggat.month,
      tenggat.day,
    );

    final hariIni = DateTime(
      sekarang.year,
      sekarang.month,
      sekarang.day,
    );

    return hariTenggat.isBefore(hariIni);
  }

  bool get terlambat => terlambatPada(DateTime.now());

  Map<String, Object?> keMap() => {
        if (id != null) 'id': id,
        'mata_kuliah_id': mataKuliahId,
        'judul': judul,
        'deskripsi': deskripsi,
        'tenggat': tenggat.millisecondsSinceEpoch,
        'selesai': selesai ? 1 : 0,
      };

  factory Tugas.dariMap(Map<String, Object?> baris) => Tugas(
        baris['judul'] as String,
        id: baris['id'] as int,
        mataKuliahId: baris['mata_kuliah_id'] as int,
        deskripsi: (baris['deskripsi'] as String?) ?? '',
        tenggat: DateTime.fromMillisecondsSinceEpoch(
          baris['tenggat'] as int,
        ),
        selesai: (baris['selesai'] as int) == 1,
      );
}

String? galatJudul(String input) {
  if (input.trim().length < 4) {
    return 'Judul minimal 4 karakter.';
  }

  return null;
}

class MataKuliah {
  final int? id;
  final String kode;
  final String nama;

  const MataKuliah(this.nama, {required this.kode, this.id});

  MataKuliah salin({String? nama, String? kode}) =>
      MataKuliah(nama ?? this.nama, id: id, kode: kode ?? this.kode);

  Map<String, Object?> keMap() => {
    if (id != null) 'id': id,
    'kode': kode,
    'nama': nama,
  };

  factory MataKuliah.dariMap(Map<String, Object?> baris) => MataKuliah(
    baris['nama'] as String,
    id: baris['id'] as int,
    kode: baris['kode'] as String,
  );
}
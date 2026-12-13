import '../model/mata_kuliah.dart';
import '../model/tugas.dart';
import 'repositori.dart';
import 'service_database.dart';

class RepositoriSqlite implements RepositoriTugas, RepositoriMataKuliah {
  RepositoriSqlite(this._service);

  final ServiceDatabase _service;

  @override
  Future<List<Tugas>> semuaTugas() async {
    final baris = await _service.bacaTugas();
    return baris.map(Tugas.dariMap).toList();
  }

  @override
  Future<void> tambahTugas(Tugas tugas) async {
    await _service.tambahTugas(tugas.keMap());
  }

  @override
  Future<void> ubahTugas(Tugas tugas) async {
    await _service.ubahTugas(tugas.keMap());
  }

  @override
  Future<void> hapusTugas(int id) async {
    await _service.hapusTugas(id);
  }

  @override
  Future<List<MataKuliah>> semuaMataKuliah() async {
    final baris = await _service.bacaMataKuliah();
    return baris.map(MataKuliah.dariMap).toList();
  }

  @override
  Future<void> tambahMataKuliah(MataKuliah mataKuliah) async {
    await _service.tambahMataKuliah(mataKuliah.keMap());
  }

  @override
  Future<void> ubahMataKuliah(MataKuliah mataKuliah) async {
    await _service.ubahMataKuliah(mataKuliah.keMap());
  }

  @override
  Future<void> hapusMataKuliah(int id) async {
    await _service.hapusMataKuliah(id);
  }

  @override
  Future<int> hitungTugas(int mataKuliahId) =>
      _service.hitungTugasDiMataKuliah(mataKuliahId);
}
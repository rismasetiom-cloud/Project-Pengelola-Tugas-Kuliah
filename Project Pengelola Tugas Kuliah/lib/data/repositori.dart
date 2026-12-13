import '../model/mata_kuliah.dart';
import '../model/tugas.dart';

abstract interface class RepositoriTugas {
  Future<List<Tugas>> semuaTugas();
  Future<void> tambahTugas(Tugas tugas);
  Future<void> ubahTugas(Tugas tugas);
  Future<void> hapusTugas(int id);
}

abstract interface class RepositoriMataKuliah {
  Future<List<MataKuliah>> semuaMataKuliah();
  Future<void> tambahMataKuliah(MataKuliah mataKuliah);
  Future<void> ubahMataKuliah(MataKuliah mataKuliah);
  Future<void> hapusMataKuliah(int id);
  Future<int> hitungTugas(int mataKuliahId);
}
import '../lib/data/repositori.dart';
import '../lib/model/tugas.dart';

class RepositoriPalsu implements RepositoriTugas {
  final List<Tugas> _daftarTugas = [];

  @override
  Future<List<Tugas>> semuaTugas() async {
    return List<Tugas>.from(_daftarTugas);
  }

  @override
  Future<void> tambahTugas(Tugas tugas) async {
    _daftarTugas.add(tugas);
  }

  @override
  Future<void> ubahTugas(Tugas tugas) async {
    final index = _daftarTugas.indexWhere((item) => item.id == tugas.id);

    if (index != -1) {
      _daftarTugas[index] = tugas;
    }
  }

  @override
  Future<void> hapusTugas(int id) async {
    _daftarTugas.removeWhere((item) => item.id == id);
  }
}

import 'package:flutter/foundation.dart';

import '../data/repositori.dart';
import '../model/tugas.dart';

enum StatusMuat { memuat, kosong, gagal, berhasil }

enum FilterStatus { semua, belumSelesai, selesai, terlambat }

class DaftarTugasNotifier extends ChangeNotifier {
  DaftarTugasNotifier(this._repositori);

  final RepositoriTugas _repositori;

  List<Tugas> _semua = [];
  bool _memuat = false;
  bool _ditutup = false;
  String? _galat;
  int? _filterMataKuliahId;
  FilterStatus _filterStatus = FilterStatus.semua;

  String? get galat => _galat;
  int? get filterMataKuliahId => _filterMataKuliahId;
  FilterStatus get filterStatus => _filterStatus;

  StatusMuat get status {
    if (_memuat) return StatusMuat.memuat;
    if (_galat != null) return StatusMuat.gagal;
    if (_semua.isEmpty) return StatusMuat.kosong;
    return StatusMuat.berhasil;
  }

  // Daftar yang sudah difilter, dipakai di layar
  List<Tugas> get daftar => _semua.where((t) {
    if (_filterMataKuliahId != null && t.mataKuliahId != _filterMataKuliahId) {
      return false;
    }
    return switch (_filterStatus) {
      FilterStatus.semua => true,
      FilterStatus.belumSelesai => !t.selesai,
      FilterStatus.selesai => t.selesai,
      FilterStatus.terlambat => t.terlambat,
    };
  }).toList();

// Ringkasan seluruh tugas, tidak terpengaruh filter.
int get total => _semua.length;

int get jumlahSelesai =>
    _semua.where((t) => t.selesai).length;

int get jumlahTerlambat =>
    _semua.where((t) => t.terlambat).length;

// Menghitung tugas berdasarkan mata kuliah.
int jumlahTugasMataKuliah(int mataKuliahId) {
  return _semua
      .where((t) => t.mataKuliahId == mataKuliahId)
      .length;
}

// Mengambil tugas berdasarkan mata kuliah dan filter aktif.
List<Tugas> tugasMataKuliah(int mataKuliahId) {
  return daftar
      .where((t) => t.mataKuliahId == mataKuliahId)
      .toList();
}

// Menghitung tugas yang sudah selesai pada mata kuliah tertentu.
int jumlahSelesaiMataKuliah(int mataKuliahId) {
  return _semua
      .where((t) =>
          t.mataKuliahId == mataKuliahId && t.selesai)
      .length;
}
  void aturFilterMataKuliah(int? id) {
    _filterMataKuliahId = id;
    _beriTahu();
  }

  void aturFilterStatus(FilterStatus filter) {
    _filterStatus = filter;
    _beriTahu();
  }

  Future<void> muat() => _jalankan(() async {});

  Future<void> tambah(Tugas tugas) =>
      _jalankan(() => _repositori.tambahTugas(tugas));

  Future<void> ubah(Tugas tugas) =>
      _jalankan(() => _repositori.ubahTugas(tugas));

  Future<void> ubahStatus(Tugas tugas) => ubah(tugas.ubahStatus());

  Future<void> hapus(int id) => _jalankan(() => _repositori.hapusTugas(id));

  Future<void> _jalankan(Future<void> Function() aksi) async {
    _memuat = true;
    _galat = null;
    _beriTahu();
    try {
      await aksi();
      _semua = await _repositori.semuaTugas();
    } catch (e) {
      _galat = 'Gagal memproses tugas: $e';
    } finally {
      _memuat = false;
      _beriTahu();
    }
  }

  void _beriTahu() {
    if (!_ditutup) notifyListeners();
  }

  @override
  void dispose() {
    _ditutup = true;
    super.dispose();
  }
}
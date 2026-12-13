import 'package:flutter/foundation.dart';

import '../data/repositori.dart';
import '../model/mata_kuliah.dart';

class MataKuliahNotifier extends ChangeNotifier {
  MataKuliahNotifier(this._repositori);

  final RepositoriMataKuliah _repositori;

  List<MataKuliah> _daftar = [];
  bool _memuat = false;
  bool _ditutup = false;
  String? _galat;

  List<MataKuliah> get daftar => List.unmodifiable(_daftar);
  bool get memuat => _memuat;
  String? get galat => _galat;

  Future<void> muat() => _jalankan(() async {});

  Future<void> tambah(MataKuliah mataKuliah) =>
      _jalankan(() => _repositori.tambahMataKuliah(mataKuliah));

  Future<void> ubah(MataKuliah mataKuliah) =>
      _jalankan(() => _repositori.ubahMataKuliah(mataKuliah));

  Future<void> hapus(int id) =>
      _jalankan(() => _repositori.hapusMataKuliah(id));

  Future<int> hitungTugas(int id) => _repositori.hitungTugas(id);

  Future<void> _jalankan(Future<void> Function() aksi) async {
    _memuat = true;
    _galat = null;
    _beriTahu();
    try {
      await aksi();
      _daftar = await _repositori.semuaMataKuliah();
    } catch (e) {
      _galat = 'Gagal memproses mata kuliah: $e';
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
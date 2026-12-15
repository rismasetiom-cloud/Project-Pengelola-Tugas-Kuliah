import 'package:flutter_test/flutter_test.dart';
import 'package:taskmate/model/tugas.dart';

void main() {
  group('Pengujian aturan tugas terlambat', () {
    final sekarang = DateTime(2026, 12, 14);

    test('Tugas belum selesai dan tenggat sudah lewat', () {
      final tugas = Tugas(
        'Laporan Praktikum',
        mataKuliahId: 1,
        tenggat: DateTime(2026, 12, 13),
      );

      expect(tugas.terlambatPada(sekarang), true);
    });

    test('Tugas yang sudah selesai tidak dianggap terlambat', () {
      final tugas = Tugas(
        'Laporan Praktikum',
        mataKuliahId: 1,
        tenggat: DateTime(2026, 12, 13),
        selesai: true,
      );

      expect(tugas.terlambatPada(sekarang), false);
    });

    test('Tugas dengan tenggat hari ini tidak dianggap terlambat', () {
      final tugas = Tugas(
        'Tugas Pemrograman',
        mataKuliahId: 1,
        tenggat: DateTime(2026, 12, 14),
      );

      expect(tugas.terlambatPada(sekarang), false);
    });
  });
}


import 'package:flutter_test/flutter_test.dart';
import '../lib/model/tugas.dart';
import '../lib/state/daftar_tugas_notifier.dart';
import 'palsu.dart';

void main() {
  group('Pengujian DaftarTugasNotifier', () {
    test('Listener menerima pemberitahuan setelah tugas ditambahkan',
        () async {
      final repositori = RepositoriPalsu();
      final notifier = DaftarTugasNotifier(repositori);

      int jumlahPemberitahuan = 0;

      notifier.addListener(() {
        jumlahPemberitahuan++;
      });

      final tugas = Tugas(
        'Laporan Praktikum',
        mataKuliahId: 1,
        tenggat: DateTime(2026, 12, 20),
      );

      await notifier.tambah(tugas);

      expect(jumlahPemberitahuan, greaterThan(0));
      expect(notifier.daftar.length, 1);
      expect(notifier.daftar.first.judul, 'Laporan Praktikum');

      notifier.dispose();
    });
  });
}

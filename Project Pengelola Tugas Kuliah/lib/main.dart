
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'data/repositori_sqlite.dart';
import 'data/service_database.dart';
import 'state/daftar_tugas_notifier.dart';
import 'state/mata_kuliah_notifier.dart';
import 'views/halaman_daftar_tugas.dart';

void main() {
  // Inisialisasi SQLite untuk Windows dan Linux.
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final repositori = RepositoriSqlite(ServiceDatabase());

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => DaftarTugasNotifier(repositori)..muat(),
        ),
        ChangeNotifierProvider(
          create: (_) => MataKuliahNotifier(repositori)..muat(),
        ),
      ],
      child: const AplikasiTugas(),
    ),
  );
}

class AplikasiTugas extends StatelessWidget {
  const AplikasiTugas({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pengelola Tugas Kuliah',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
        useMaterial3: true,
      ),
      home: const HalamanDaftarTugas(),
    );
  }
}

// Sementara saja, nanti diganti layar buatan Orang 3.
class HalamanSementara extends StatelessWidget {
  const HalamanSementara({super.key});

  @override
  Widget build(BuildContext context) {
    final tugas = context.watch<DaftarTugasNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengelola Tugas Kuliah'),
      ),
      body: Center(
        child: Text(
          'Status: ${tugas.status.name}, total: ${tugas.total}',
        ),
      ),
    );
  }
}
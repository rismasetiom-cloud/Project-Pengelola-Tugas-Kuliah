import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/repositori_sqlite.dart';
import 'data/service_database.dart';
import 'state/daftar_tugas_notifier.dart';
import 'state/mata_kuliah_notifier.dart';

void main() {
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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const HalamanSementara(),
    );
  }
}

// Sementara saja, nanti diganti layar buatan Orang 3
class HalamanSementara extends StatelessWidget {
  const HalamanSementara({super.key});

  @override
  Widget build(BuildContext context) {
    final tugas = context.watch<DaftarTugasNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Pengelola Tugas Kuliah')),
      body: Center(
        child: Text('Status: ${tugas.status.name}, total: ${tugas.total}'),
      ),
    );
  }
}
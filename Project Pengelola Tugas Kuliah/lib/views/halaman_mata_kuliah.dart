
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/mata_kuliah.dart';
import '../state/mata_kuliah_notifier.dart';
import '../state/daftar_tugas_notifier.dart';

class HalamanMataKuliah extends StatefulWidget {
  const HalamanMataKuliah({super.key});

  @override
  State<HalamanMataKuliah> createState() =>
      _HalamanMataKuliahState();
}

class _HalamanMataKuliahState extends State<HalamanMataKuliah> {
  Future<void> _tampilForm({MataKuliah? mataKuliah}) async {
    final formKey = GlobalKey<FormState>();
    final kodeController =
        TextEditingController(text: mataKuliah?.kode ?? '');
    final namaController =
        TextEditingController(text: mataKuliah?.nama ?? '');

    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            mataKuliah == null
                ? 'Tambah Mata Kuliah'
                : 'Edit Mata Kuliah',
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: kodeController,
                  decoration: const InputDecoration(
                    labelText: 'Kode Mata Kuliah',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Kode wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Mata Kuliah',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama wajib diisi';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (hasil == true && mounted) {
      final notifier = context.read<MataKuliahNotifier>();
      final data = MataKuliah(
        namaController.text.trim(),
        kode: kodeController.text.trim(),
        id: mataKuliah?.id,
      );

      try {
        if (mataKuliah == null) {
          await notifier.tambah(data);
        } else {
          await notifier.ubah(data);
        }

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data mata kuliah berhasil disimpan')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: $e')),
        );
      }
    }

    kodeController.dispose();
    namaController.dispose();
  }

  Future<void> _hapus(MataKuliah mataKuliah) async {
    if (mataKuliah.id == null) return;

    final notifier = context.read<MataKuliahNotifier>();
    final jumlahTugas = await notifier.hitungTugas(mataKuliah.id!);

    if (!mounted) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Mata Kuliah?'),
        content: Text(
          'Mata kuliah "${mataKuliah.nama}" akan dihapus. '
          '$jumlahTugas tugas yang terkait juga akan ikut terhapus. '
          'Apakah kamu yakin?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true && mounted) {
      try {
        await notifier.hapus(mataKuliah.id!);

        if (!mounted) return;

        context.read<DaftarTugasNotifier>()
        .aturFilterMataKuliah(null);

        await context.read<DaftarTugasNotifier>().muat();

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mata kuliah berhasil dihapus')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MataKuliahNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Mata Kuliah'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _tampilForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Mata Kuliah'),
      ),
      body: Builder(
        builder: (context) {
          if (state.memuat) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.galat != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Gagal memuat: ${state.galat}'),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: state.muat,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          if (state.daftar.isEmpty) {
            return const Center(
              child: Text('Belum ada mata kuliah. Silakan tambahkan.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: state.daftar.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final mataKuliah = state.daftar[index];

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.menu_book),
                  ),
                  title: Text(mataKuliah.nama),
                  subtitle: Text('Kode: ${mataKuliah.kode}'),
                  trailing: PopupMenuButton<String>(
                    onSelected: (pilihan) {
                      if (pilihan == 'edit') {
                        _tampilForm(mataKuliah: mataKuliah);
                      } else if (pilihan == 'hapus') {
                        _hapus(mataKuliah);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: 'hapus',
                        child: Text('Hapus'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

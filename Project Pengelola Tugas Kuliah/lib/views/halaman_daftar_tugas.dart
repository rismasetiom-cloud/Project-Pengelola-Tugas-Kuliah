import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/tugas.dart';
import '../model/mata_kuliah.dart';
import '../state/daftar_tugas_notifier.dart';
import '../state/mata_kuliah_notifier.dart';
import 'halaman_mata_kuliah.dart';
import 'form_tugas.dart';

class HalamanDaftarTugas extends StatefulWidget {
  const HalamanDaftarTugas({super.key});

  @override
  State<HalamanDaftarTugas> createState() => _HalamanDaftarTugasState();
}

class _HalamanDaftarTugasState extends State<HalamanDaftarTugas> {
  final TextEditingController _pencarian = TextEditingController();

  static const Color biru = Color(0xFF6685D9);
  static const Color latar = Color(0xFFF8F9FF);
  static const Color lavender = Color(0xFFE8EBFF);
  static const Color teks = Color(0xFF30364F);

  @override
  void dispose() {
    _pencarian.dispose();
    super.dispose();
  }

  // Fungsi untuk menambahkan tugas baru.
  Future<void> _tambahTugas() async {
    final mataKuliah = context.read<MataKuliahNotifier>();

    if (mataKuliah.daftar.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tambahkan mata kuliah terlebih dahulu.'),
        ),
      );
      return;
    }

    final hasil = await Navigator.push<Tugas>(
      context,
      MaterialPageRoute(
        builder: (_) => FormTugas(
          daftarMataKuliah: mataKuliah.daftar,
        ),
      ),
    );

    if (!mounted || hasil == null) return;

    final notifier = context.read<DaftarTugasNotifier>();

    await notifier.tambah(hasil);

    if (!mounted) return;

    if (notifier.galat != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(notifier.galat!)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tugas berhasil ditambahkan.'),
        ),
      );
    }
  }

  // Fungsi untuk mengubah tugas yang sudah ada.
  Future<void> _ubahTugas(Tugas tugas) async {
    final mataKuliah = context.read<MataKuliahNotifier>();

    final hasil = await Navigator.push<Tugas>(
      context,
      MaterialPageRoute(
        builder: (_) => FormTugas(
          daftarMataKuliah: mataKuliah.daftar,
          tugas: tugas,
        ),
      ),
    );

    if (!mounted || hasil == null) return;

    final notifier = context.read<DaftarTugasNotifier>();

    await notifier.ubah(hasil);

    if (!mounted) return;

    if (notifier.galat != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(notifier.galat!)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tugas berhasil diperbarui.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tugas = context.watch<DaftarTugasNotifier>();
    final mataKuliah = context.watch<MataKuliahNotifier>();

    return Scaffold(
      backgroundColor: latar,
      appBar: AppBar(
        backgroundColor: latar,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TaskMate',
              style: TextStyle(
                color: teks,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Small steps, big grades ✨',
              style: TextStyle(
                color: Colors.blueGrey,
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Kelola mata kuliah',
            onPressed: () async {
              final notifierMk = context.read<MataKuliahNotifier>();
              final notifierTugas = context.read<DaftarTugasNotifier>();

              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HalamanMataKuliah(),
                ),
              );

              if (!context.mounted) return;

              await notifierMk.muat();
              await notifierTugas.muat();
            },
            icon: const Icon(
              Icons.school_outlined,
              color: teks,
              size: 27,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: teks,
        foregroundColor: Colors.white,
        elevation: 4,
        onPressed: _tambahTugas,
        child: const Icon(Icons.add, size: 30),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
            child: TextField(
              controller: _pencarian,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari judul tugas...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _pencarian.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _pencarian.clear();
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFFE5E7F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: biru, width: 1.5),
                ),
              ),
            ),
          ),
          _filterStatus(tugas),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
            child: _filterMataKuliah(mataKuliah.daftar, tugas),
          ),
          _ringkasan(tugas),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Tugas',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: teks,
                  ),
                ),
                Text(
                  '${tugas.daftar.length} tugas',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blueGrey,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isiDaftar(tugas, mataKuliah.daftar),
          ),
        ],
      ),
    );
  }

  
Widget _ringkasan(DaftarTugasNotifier state) {
  final total = state.total;
  final selesai = state.jumlahSelesai;
  final terlambat = state.jumlahTerlambat;
  final progres = total == 0 ? 0.0 : selesai / total;

  return Container(
    margin: const EdgeInsets.fromLTRB(16, 4, 16, 14),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [
          Color(0xFFEAF0FF),
          Color(0xFFF2F0FF),
        ],
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFDDE4FF)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Ringkasan tugas',
                style: TextStyle(
                  color: teks,
                  fontSize: 14,
                ),
              ),
            ),
            Icon(
              Icons.auto_graph_rounded,
              color: biru,
            ),
          ],
        ),
        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: _itemRingkasan(
                'Total tugas',
                total.toString(),
                Icons.assignment_rounded,
                biru,
              ),
            ),
            Expanded(
              child: _itemRingkasan(
                'Selesai',
                selesai.toString(),
                Icons.check_circle_rounded,
                Colors.green,
              ),
            ),
            Expanded(
              child: _itemRingkasan(
                'Terlambat',
                terlambat.toString(),
                Icons.warning_rounded,
                Colors.red,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: progres,
            minHeight: 9,
            backgroundColor: Colors.white,
            color: biru,
          ),
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            const Expanded(
              child: Text(
                'Tetap semangat! 🚀',
                style: TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 12,
                ),
              ),
            ),
            Text(
              '${(progres * 100).round()}%',
              style: const TextStyle(
                color: biru,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

Widget _itemRingkasan(
  String judul,
  String jumlah,
  IconData ikon,
  Color warna,
) {
  return Column(
    children: [
      Icon(ikon, color: warna, size: 22),
      const SizedBox(height: 5),
      Text(
        jumlah,
        style: TextStyle(
          color: warna,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      Text(
        judul,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: teks,
          fontSize: 11,
        ),
      ),
    ],
  );
}


  Widget _filterMataKuliah(
    List<MataKuliah> daftar,
    DaftarTugasNotifier state,
  ) {
    return DropdownButtonFormField<int?>(
      initialValue: state.filterMataKuliahId,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Mata kuliah',
        prefixIcon: const Icon(Icons.menu_book_outlined),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE5E7F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE5E7F0)),
        ),
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('Semua mata kuliah'),
        ),
        ...daftar.map(
          (mk) => DropdownMenuItem<int?>(
            value: mk.id,
            child: Text(
              '${mk.kode} - ${mk.nama}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
      onChanged: state.aturFilterMataKuliah,
    );
  }

  Widget _filterStatus(DaftarTugasNotifier state) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Row(
        children: [
          _chip('Semua', FilterStatus.semua, state),
          _chip('Belum selesai', FilterStatus.belumSelesai, state),
          _chip('Selesai', FilterStatus.selesai, state),
          _chip('Terlambat', FilterStatus.terlambat, state),
        ],
      ),
    );
  }

  Widget _chip(
    String label,
    FilterStatus filter,
    DaftarTugasNotifier state,
  ) {
    final selected = state.filterStatus == filter;

    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: lavender,
        backgroundColor: Colors.white,
        side: BorderSide(
          color: selected ? lavender : const Color(0xFFE2E4EC),
        ),
        labelStyle: TextStyle(
          color: selected ? biru : teks,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        onSelected: (_) => state.aturFilterStatus(filter),
      ),
    );
  }

  Widget _isiDaftar(
    DaftarTugasNotifier state,
    List<MataKuliah> daftarMk,
  ) {
    if (state.status == StatusMuat.memuat) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == StatusMuat.gagal) {
      return _keadaanKosong(
        Icons.cloud_off_outlined,
        state.galat ?? 'Terjadi kesalahan.',
        tombol: true,
        aksi: state.muat,
      );
    }

    if (state.status == StatusMuat.kosong) {
      return _keadaanKosong(
        Icons.event_note_outlined,
        'Belum ada tugas.',
        keterangan: 'Yuk, tambahkan tugas kuliah pertamamu!',
      );
    }

    final hasil = state.daftar.where((t) {
      return t.judul.toLowerCase().contains(
            _pencarian.text.trim().toLowerCase(),
          );
    }).toList();

    if (hasil.isEmpty) {
      return _keadaanKosong(
        Icons.search_off_rounded,
        'Tidak ada tugas yang cocok.',
        keterangan: 'Coba ubah kata kunci atau filter pencarian.',
      );
    }

    return RefreshIndicator(
      onRefresh: state.muat,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
        itemCount: hasil.length,
        itemBuilder: (context, index) {
          final item = hasil[index];
          final mk = daftarMk.where((m) => m.id == item.mataKuliahId);
          final namaMk = mk.isEmpty ? 'Mata kuliah' : mk.first.nama;

          return _kartuTugas(item, namaMk, state);
        },
      ),
    );
  }

  Widget _kartuTugas(
    Tugas item,
    String namaMk,
    DaftarTugasNotifier state,
  ) {
    final terlambat = item.terlambat && !item.selesai;

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE9EAF1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: item.selesai,
              activeColor: biru,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              onChanged: (_) => state.ubahStatus(item),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 5,
                    children: [
                      _label(namaMk, const Color(0xFFE7EFFB)),
                      if (terlambat)
                        _label('Terlambat', const Color(0xFFFBE5E2)),
                      if (item.selesai)
                        _label('Selesai', const Color(0xFFE2F3E9)),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Text(
                    item.judul,
                    style: TextStyle(
                      color: teks,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      decoration: item.selesai
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: terlambat ? Colors.red : Colors.blueGrey,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'Tenggat: ${_formatTanggal(item.tenggat)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: terlambat ? Colors.red : Colors.blueGrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.blueGrey),
              onSelected: (aksi) async {
                if (aksi == 'ubah') {
                  await _ubahTugas(item);
                } else if (aksi == 'hapus') {
                  final setuju = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Hapus tugas?'),
                      content: Text(
                        'Tugas "${item.judul}" akan dihapus.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext, false),
                          child: const Text('Batal'),
                        ),
                        FilledButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext, true),
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
                  );

                  if (setuju == true && item.id != null) {
                    await state.hapus(item.id!);
                  }
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'ubah', child: Text('Edit')),
                PopupMenuItem(value: 'hapus', child: Text('Hapus')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String teksLabel, Color warna) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        teksLabel,
        style: const TextStyle(
          fontSize: 10,
          color: teks,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _keadaanKosong(
    IconData ikon,
    String judul, {
    String? keterangan,
    bool tombol = false,
    VoidCallback? aksi,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 55, color: const Color(0xFFAAB5D8)),
            const SizedBox(height: 14),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: teks,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (keterangan != null) ...[
              const SizedBox(height: 6),
              Text(
                keterangan,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 12,
                ),
              ),
            ],
            if (tombol) ...[
              const SizedBox(height: 14),
              FilledButton(
                onPressed: aksi,
                child: const Text('Coba lagi'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatTanggal(DateTime tanggal) {
    final d = tanggal.day.toString().padLeft(2, '0');
    final m = tanggal.month.toString().padLeft(2, '0');
    return '$d-$m-${tanggal.year}';
  }
}
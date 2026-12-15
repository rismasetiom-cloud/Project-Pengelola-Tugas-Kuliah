
import 'package:flutter/material.dart';

import '../model/tugas.dart';
import '../model/mata_kuliah.dart';

class FormTugas extends StatefulWidget {
  const FormTugas({
    super.key,
    required this.daftarMataKuliah,
    this.tugas,
  });

  final List<MataKuliah> daftarMataKuliah;
  final Tugas? tugas;

  @override
  State<FormTugas> createState() => _FormTugasState();
}

class _FormTugasState extends State<FormTugas> {
  final _form = GlobalKey<FormState>();

  late final TextEditingController _judulController;
  late final TextEditingController _deskripsiController;

  int? _mataKuliahId;
  DateTime? _tenggat;

  bool get _modeEdit => widget.tugas != null;

  @override
  void initState() {
    super.initState();

    _judulController = TextEditingController(
      text: widget.tugas?.judul ?? '',
    );

    _deskripsiController = TextEditingController(
      text: widget.tugas?.deskripsi ?? '',
    );

    _mataKuliahId = widget.tugas?.mataKuliahId;
    _tenggat = widget.tugas?.tenggat;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pilihTenggat() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _tenggat ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (!mounted) return;

    if (tanggal != null) {
      setState(() {
        _tenggat = tanggal;
      });
    }
  }

  void _simpan() {
    if (!_form.currentState!.validate()) {
      return;
    }

    if (_mataKuliahId == null || _tenggat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih mata kuliah dan tanggal tenggat.'),
        ),
      );
      return;
    }

    final judul = _judulController.text.trim();
    final deskripsi = _deskripsiController.text.trim();

    final hasil = _modeEdit
        ? widget.tugas!.salin(
            judul: judul,
            deskripsi: deskripsi,
            mataKuliahId: _mataKuliahId!,
            tenggat: _tenggat!,
          )
        : Tugas(
            judul,
            mataKuliahId: _mataKuliahId!,
            deskripsi: deskripsi,
            tenggat: _tenggat!,
          );

    Navigator.pop<Tugas>(context, hasil);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _modeEdit ? 'Edit Tugas' : 'Tambah Tugas',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _judulController,
                decoration: const InputDecoration(
                  labelText: 'Judul Tugas',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => galatJudul(value ?? ''),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _deskripsiController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Tugas',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<int>(
                initialValue: _mataKuliahId,
                decoration: const InputDecoration(
                  labelText: 'Mata Kuliah',
                  border: OutlineInputBorder(),
                ),
                items: widget.daftarMataKuliah
                    .where((mk) => mk.id != null)
                    .map(
                      (mk) => DropdownMenuItem<int>(
                        value: mk.id,
                        child: Text('${mk.kode} - ${mk.nama}'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _mataKuliahId = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Pilih mata kuliah.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: _pilihTenggat,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  _tenggat == null
                      ? 'Pilih Tanggal Tenggat'
                      : '${_tenggat!.day.toString().padLeft(2, '0')}-'
                        '${_tenggat!.month.toString().padLeft(2, '0')}-'
                        '${_tenggat!.year}',
                ),
              ),

              const SizedBox(height: 24),

              FilledButton(
                onPressed: _simpan,
                child: Text(
                  _modeEdit ? 'Simpan Perubahan' : 'Simpan Tugas',
                ),
              ),

              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

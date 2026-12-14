
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

typedef BarisMentah = Map<String, Object?>;

class ServiceDatabase {
  static const _namaBerkas = 'tugas_kuliah.db';
  static const _versi = 2;

  Future<Database>? _bukaDb;

  Future<Database> get _db => _bukaDb ??= _bukaBaru();

  Future<Database> _bukaBaru() async {
    final lokasi = join(
      await getDatabasesPath(),
      _namaBerkas,
    );

    return openDatabase(
      lokasi,
      version: _versi,
      onConfigure: _siapkan,
      onCreate: _buat,
      onUpgrade: _upgrade,
    );
  }

  Future<void> _siapkan(Database db) {
    return db.execute('PRAGMA foreign_keys = ON');
  }

  // Struktur database untuk instalasi baru.
  Future<void> _buat(Database db, int versi) async {
    await db.execute('''
      CREATE TABLE mata_kuliah (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kode TEXT NOT NULL,
        nama TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tugas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mata_kuliah_id INTEGER NOT NULL,
        judul TEXT NOT NULL,
        deskripsi TEXT NOT NULL DEFAULT '',
        tenggat INTEGER NOT NULL,
        selesai INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (mata_kuliah_id)
          REFERENCES mata_kuliah (id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_tugas_mata_kuliah '
      'ON tugas (mata_kuliah_id)',
    );
  }

  // Migrasi database versi lama ke versi baru.
  Future<void> _upgrade(
    Database db,
    int versiLama,
    int versiBaru,
  ) async {
    if (versiLama < 2) {
      await db.execute('''
        ALTER TABLE tugas
        ADD COLUMN deskripsi TEXT NOT NULL DEFAULT ''
      ''');
    }
  }

  Future<List<BarisMentah>> bacaMataKuliah() async {
    final db = await _db;
    return db.query(
      'mata_kuliah',
      orderBy: 'nama COLLATE NOCASE ASC',
    );
  }

  Future<int> tambahMataKuliah(BarisMentah baris) async {
    final db = await _db;
    return db.insert('mata_kuliah', baris);
  }

  Future<int> ubahMataKuliah(BarisMentah baris) async {
    final db = await _db;
    return db.update(
      'mata_kuliah',
      baris,
      where: 'id = ?',
      whereArgs: [baris['id']],
    );
  }

  Future<int> hapusMataKuliah(int id) async {
    final db = await _db;
    return db.delete(
      'mata_kuliah',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> hitungTugasDiMataKuliah(int mataKuliahId) async {
    final db = await _db;

    final hasil = await db.rawQuery(
      'SELECT COUNT(*) FROM tugas WHERE mata_kuliah_id = ?',
      [mataKuliahId],
    );

    return Sqflite.firstIntValue(hasil) ?? 0;
  }

  Future<List<BarisMentah>> bacaTugas() async {
    final db = await _db;

    return db.query(
      'tugas',
      orderBy: 'tenggat ASC, id ASC',
    );
  }

  Future<List<BarisMentah>> bacaTugasPerMataKuliah(
    int mataKuliahId,
  ) async {
    final db = await _db;

    return db.query(
      'tugas',
      where: 'mata_kuliah_id = ?',
      whereArgs: [mataKuliahId],
      orderBy: 'tenggat ASC, id ASC',
    );
  }

  Future<int> tambahTugas(BarisMentah baris) async {
    final db = await _db;
    return db.insert('tugas', baris);
  }

  Future<int> ubahTugas(BarisMentah baris) async {
    final db = await _db;

    return db.update(
      'tugas',
      baris,
      where: 'id = ?',
      whereArgs: [baris['id']],
    );
  }

  Future<int> hapusTugas(int id) async {
    final db = await _db;

    return db.delete(
      'tugas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
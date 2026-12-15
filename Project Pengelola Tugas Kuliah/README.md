
# TaskMate — Pengelola Tugas Kuliah

TaskMate adalah aplikasi mobile berbasis Flutter untuk membantu mahasiswa mengelola tugas kuliah secara offline. Pengguna dapat menambahkan, mengubah, melihat, menghapus, dan mengelompokkan tugas berdasarkan mata kuliah serta status pengerjaannya.

## 1. Fitur Aplikasi

- Menambahkan tugas kuliah.
- Mengubah informasi tugas.
- Menghapus tugas.
- Menandai tugas sebagai selesai atau belum selesai.
- Mengelola data mata kuliah.
- Mencari tugas berdasarkan judul.
- Memfilter tugas berdasarkan mata kuliah dan status.
- Menampilkan ringkasan jumlah tugas.
- Menampilkan indikator tugas terlambat.
- Menyimpan data secara lokal menggunakan SQLite.
- Tetap dapat digunakan tanpa koneksi internet.

## 2. Teknologi yang Digunakan

- Flutter: framework pengembangan aplikasi.
- Dart: bahasa pemrograman.
- SQLite: penyimpanan data lokal.
- sqflite: penghubung aplikasi dengan SQLite.
- Provider: pengelolaan dan penyediaan state.
- ChangeNotifier: pemberitahuan perubahan data.
- flutter_test: pengujian otomatis.

## 3. Cara Menjalankan Aplikasi

Pastikan Flutter SDK sudah terpasang.

1. Buka folder proyek melalui Visual Studio Code.
2. Buka terminal pada folder proyek.
3. Jalankan perintah:

```bash
flutter pub get
```

4. Jalankan aplikasi pada emulator atau perangkat yang tersedia:

```bash
flutter run
```

Untuk menjalankan melalui Chrome:

```bash
flutter run -d chrome
```

## 4. Arsitektur Aplikasi

Aplikasi menggunakan pola arsitektur MVVM (Model-View-ViewModel) dengan Repository dan Service.

### Model
Berada di folder `lib/model/`.

- `tugas.dart`: menyimpan struktur dan aturan data tugas.
- `mata_kuliah.dart`: menyimpan struktur data mata kuliah.

### View
Berada di folder `lib/views/`.

- `halaman_daftar_tugas.dart`: menampilkan daftar tugas, pencarian, filter, dan ringkasan.
- `halaman_mata_kuliah.dart`: menampilkan dan mengelola mata kuliah.
- `form_tugas.dart`: menangani formulir tambah dan edit tugas.

### ViewModel / State
Berada di folder `lib/state/`.

- `daftar_tugas_notifier.dart`: mengelola data tugas, filter, ringkasan, dan perubahan state.
- `mata_kuliah_notifier.dart`: mengelola state data mata kuliah.

### Repository dan Service
Berada di folder `lib/data/`.

- `repositori.dart`: mendefinisikan kontrak operasi data.
- `repositori_sqlite.dart`: menghubungkan operasi repository dengan SQLite.
- `service_database.dart`: menangani pembuatan database dan operasi penyimpanan lokal.

### Alur Arsitektur

```text
View
  |
  v
ViewModel / ChangeNotifier
  |
  v
Repository
  |
  v
Service Database
  |
  v
SQLite
```

Data yang diambil dari SQLite diteruskan kembali melalui Repository dan ViewModel untuk ditampilkan pada View.

## 5. Struktur Database

Database menggunakan nama `tugas_kuliah.db` dengan dua tabel utama.

### Tabel mata_kuliah

| Kolom | Tipe Data | Keterangan |
|---|---|---|
| id | INTEGER | Primary Key, Auto Increment |
| kode | TEXT | Kode mata kuliah |
| nama | TEXT | Nama mata kuliah |

### Tabel tugas

| Kolom | Tipe Data | Keterangan |
|---|---|---|
| id | INTEGER | Primary Key, Auto Increment |
| mata_kuliah_id | INTEGER | Foreign Key |
| judul | TEXT | Judul tugas |
| deskripsi | TEXT | Deskripsi tugas |
| tenggat | INTEGER | Tanggal tenggat dalam timestamp |
| selesai | INTEGER | Status tugas (0 atau 1) |

### Relasi Antar Tabel

- Satu mata kuliah dapat memiliki banyak tugas.
- Setiap tugas terhubung dengan satu mata kuliah melalui `mata_kuliah_id`.
- Foreign Key menghubungkan `tugas.mata_kuliah_id` dengan `mata_kuliah.id`.
- Penghapusan mata kuliah menggunakan aturan `ON DELETE CASCADE`, sehingga tugas yang terkait ikut terhapus.
- Foreign key diaktifkan melalui `PRAGMA foreign_keys = ON`.

## 6. Aturan Bisnis

Tugas dinyatakan terlambat apabila:

- Tanggal tenggat sudah melewati tanggal hari ini.
- Status tugas masih belum selesai.

Tugas yang sudah selesai tidak dianggap terlambat meskipun tanggal tenggatnya telah lewat. Tugas dengan tenggat hari ini juga belum dianggap terlambat.

Judul tugas harus memiliki minimal empat karakter setelah spasi di awal dan akhir dihapus.

## 7. Pengujian Otomatis

Pengujian dilakukan menggunakan Flutter Test.

### Test 1 — Aturan Tugas Terlambat

File: `test/tugas_test.dart`

Pengujian mencakup:
1. Tugas belum selesai dengan tenggat yang sudah lewat.
2. Tugas sudah selesai tidak dianggap terlambat.
3. Tugas dengan tenggat hari ini tidak dianggap terlambat.

Hasil: 3 pengujian berhasil.

### Test 2 — DaftarTugasNotifier

File: `test/notifier_test.dart`

Pengujian memastikan:
1. Listener menerima pemberitahuan setelah tugas ditambahkan.
2. Data tugas berhasil masuk ke daftar notifier.

Pengujian menggunakan repository palsu pada `test/palsu.dart` agar tidak bergantung pada database asli.

Hasil: 1 pengujian berhasil.

### Menjalankan Pengujian

Jalankan seluruh pengujian dengan perintah:

```bash
flutter test
```

Hasil pengujian terakhir:

```text
00:01 +4: All tests passed!
```

## 8. Pengujian Manual

Pengujian manual dilakukan melalui aplikasi pada emulator.

| No. | Skenario Pengujian | Hasil |
|---|---|---|
| 1 | Membuka aplikasi | Berhasil |
| 2 | Menambahkan tugas | Berhasil |
| 3 | Mengubah tugas | Berhasil |
| 4 | Validasi judul tugas | Berhasil |
| 5 | Menampilkan daftar tugas | Berhasil |
| 6 | Pencarian dan filter tugas | Berhasil |
| 7 | Menampilkan ringkasan tugas | Berhasil |

## 9. Penyimpanan Offline

TaskMate menggunakan SQLite untuk menyimpan data secara lokal pada perangkat. Operasi tambah, baca, ubah, dan hapus data dilakukan melalui database lokal sehingga aplikasi tidak membutuhkan API atau koneksi internet untuk pengelolaan data.

## 10. Tim Pengembang

Nama anggota kelompok dan pembagian tugas:

| No. | Nama Anggota | Tugas |
|---|---|---|
| 1 | [Fachreza Huditama] | Model dan database |
| 2 | [Fasaufa fiaunilla] | Repository dan state management |
| 3 | [Risma Setio Mutafiroh] | Halaman daftar dan navigasi |
| 4 | [Cahaya Wulandari] | Form, ringkasan, testing, dan dokumentasi |

---
TaskMate — Aplikasi Pengelola Tugas Kuliah

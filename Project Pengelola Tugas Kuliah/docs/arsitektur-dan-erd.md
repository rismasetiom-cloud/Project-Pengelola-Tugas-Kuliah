
# Dokumentasi Arsitektur dan Database TaskMate

## 1. Diagram Arsitektur MVVM

TaskMate menggunakan pola arsitektur MVVM yang memisahkan tampilan aplikasi, pengelolaan state, dan pengolahan data.

```mermaid
flowchart TD
    A[View]
    B[ViewModel / ChangeNotifier]
    C[Repository Interface]
    D[Repository SQLite]
    E[Service Database]
    F[(SQLite Database)]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> E
    E --> D
    D --> C
    C --> B
    B --> A
```

### Penjelasan Komponen

1. **View:** Menampilkan antarmuka aplikasi, seperti halaman daftar tugas, halaman mata kuliah, dan formulir tugas.
2. **ViewModel:** Mengelola state dan logika tampilan menggunakan ChangeNotifier.
3. **Repository Interface:** Menentukan kontrak operasi pengelolaan data.
4. **Repository SQLite:** Mengimplementasikan operasi data melalui SQLite.
5. **Service Database:** Menangani koneksi, pembuatan tabel, dan operasi database.
6. **SQLite:** Menyimpan data tugas dan mata kuliah secara lokal.

## 2. Diagram Relasi Database (ERD)

```mermaid
erDiagram
    MATA_KULIAH ||--o{ TUGAS : memiliki

    MATA_KULIAH {
        INTEGER id PK
        TEXT kode
        TEXT nama
    }

    TUGAS {
        INTEGER id PK
        INTEGER mata_kuliah_id FK
        TEXT judul
        TEXT deskripsi
        INTEGER tenggat
        INTEGER selesai
    }
```

### Penjelasan Relasi

- Tabel `mata_kuliah` menyimpan data mata kuliah.
- Tabel `tugas` menyimpan data tugas kuliah.
- Kolom `mata_kuliah_id` pada tabel `tugas` merupakan Foreign Key yang mengacu pada `id` tabel `mata_kuliah`.
- Satu mata kuliah dapat memiliki banyak tugas.
- Setiap tugas hanya terhubung dengan satu mata kuliah.
- Relasi menggunakan aturan `ON DELETE CASCADE`, sehingga tugas yang terkait ikut terhapus ketika mata kuliahnya dihapus.

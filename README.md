# Mini Project: Public Service Request Data Warehouse

## Identitas Pengembang

- **Nama:** Popo Nugroho
- **Mata Kuliah:** Data Engineering
- **Jenis Proyek:** Mini Project 1
- **Pengerjaan:** Individu

Bangun data warehouse kecil dari data permohonan layanan (**simulasi**, bukan data nyata), mulai dari ingestion sampai tabel dimensi dan fact di PostgreSQL, lalu validasi dengan SQL.

## Isi repository

| Path | Isi |
|---|---|
| `docker-compose.yml` | PostgreSQL 16 + Adminer (sudah siap) |
| `data/service_requests_raw.csv` | sekitar 1.500 permohonan layanan tahun 2024 |
| `data/unit_mapping.csv` | daftar unit, termasuk perubahan nama |
| `scripts/load_staging.sh` | memuat kedua CSV ke staging (sudah siap) |
| `sql/00_staging.sql` | tabel staging (sudah siap) |
| `sql/01_clean.sql` … `04_validation.sql` | **dikerjakan peserta** |

## Mulai

```bash
git init && git add . && git commit -m "Starter"
docker compose up -d
./scripts/load_staging.sh
```

Berhasil kalau muncul `stg_service_requests 1500` dan `stg_unit_mapping 6`.

Kalau muncul `Permission denied`, jalankan dengan: `bash scripts/load_staging.sh`

Menjalankan file SQL:
```bash
docker compose exec -T db psql -U postgres -f /sql/01_clean.sql
```
Masuk ke psql: `docker compose exec db psql -U postgres`. Adminer: http://localhost:8080 (System PostgreSQL, Server `db`, user `postgres`, password `contoh123`).

## Tugas

| No | Tugas | Sesi | Output |
|---|---|---|---|
| 1 | Jalankan PostgreSQL dengan Docker Compose, buat repository Git dengan README | 3, 4 | container jalan, repository |
| 2 | Muat kedua CSV ke tabel staging dengan shell script | 2, 4 | **sudah disiapkan** |
| 3 | Bersihkan duplikat, NULL, dan penulisan status yang tidak konsisten di SQL | 6 | `sql/01_clean.sql` |
| 4 | Buat `dim_unit` dengan SCD Type 2 untuk unit yang berganti nama, dan `dim_service_type` | 5 | `sql/02_dim.sql` |
| 5 | Buat `fact_service_request` dengan deduplikasi dan measure `processing_days` | 6 | `sql/03_fact.sql` |
| 6 | Tulis 3 query validasi, lalu merge ke `main` lewat feature branch | 3, 5, 6 | `sql/04_validation.sql` |

Saran alur Git: buat branch `feature/dwh`, commit setiap tugas selesai, lalu merge ke `main`.

## Pengumpulan

Satu repository GitLab **publik** (milik masing-masing peserta) berisi Compose, shell script, SQL (clean, dimensi, fact), query validasi, dan README yang menjelaskan keputusan cleaning dan modeling.

- **Deadline:** Senin sebelum Sesi 7, pukul 23:59 WIB. Isi link repository GitLab di Google Sheets **Mini Project 1 Submission** (link ada di guideline), di baris nama masing-masing.
- **Presentasi:** 1 jam pertama Sesi 7, maksimal 10 menit per peserta (6–7 menit presentasi, 3–4 menit tanya jawab).
- **Terlambat:** nilai dikurangi 5 poin. Plagiat: nilai 0.

## Penilaian

Nilai akhir = presentasi dan tanya jawab 60% + repository 40%. Rubrik lengkap ada di **Mini Project 1 Guideline** (link dibagikan di grup kelas).

### Kriteria repository

| Kriteria | Indikator yang baik |
|---|---|
| Environment dan ingestion | container berjalan, data termuat ke staging lewat script yang bisa dijalankan ulang |
| Data cleaning | semua masalah data yang disisipkan terdeteksi dan ditangani di SQL, dengan alasan singkat |
| Dimensional model | tabel dimensi dan fact sesuai rancangan, termasuk SCD untuk unit yang berganti nama dan deduplikasi fact |
| Validasi dan Git | query validasi benar dan sesuai data, riwayat commit dan merge rapi |

---

# Dokumentasi Implementasi Mini Project

## 1. Tujuan Proyek

Proyek ini bertujuan membangun Data Warehouse
permohonan layanan publik menggunakan data simulasi tahun
2024, mulai dari proses ingestion, data cleaning,
dimensional modeling, hingga validasi dan analisis data.

Data Warehouse digunakan untuk menganalisis durasi
pemrosesan permohonan berdasarkan unit organisasi
dan jenis layanan.

## 2. Teknologi yang Digunakan

| Teknologi | Fungsi |
|---|---|
| Docker Compose | Menjalankan lingkungan database |
| PostgreSQL 16 | Penyimpanan dan pengolahan data |
| Adminer | Eksplorasi dan pemeriksaan database |
| Bash | Otomatisasi data ingestion |
| SQL | Transformasi, pemodelan, dan validasi data |
| Git | Version control |
| GitLab | Repository dan publikasi proyek |
| WSL Ubuntu | Lingkungan pengembangan |

## 3. Dataset

Dataset merupakan data simulasi, bukan data layanan nyata.

| Dataset | Jumlah baris | Keterangan |
|---|---:|---|
| service_requests_raw.csv | 1500 | Permohonan layanan tahun 2024 |
| unit_mapping.csv | 6 | Referensi dan riwayat perubahan unit |

File CSV sumber dipertahankan tanpa perubahan.
Seluruh proses transformasi dilakukan menggunakan SQL.

## 4. Arsitektur Pipeline

Pendekatan yang digunakan adalah ELT
(Extract, Load, Transform).

Alur pemrosesan data:

```text
CSV permohonan --> Staging --> Clean --------+
                                |             |
                                v             v
                         dim_service_type --> Fact
                                              ^
CSV unit mapping --> Staging --> dim_unit ----+
                                              |
                                              v
                                    Validation & Analytics
```

## 5. Cara Menjalankan Proyek

Jalankan perintah berikut dari direktori repository
yang telah diunduh atau di-clone. Tidak perlu
melakukan git init ulang pada repository hasil clone.

Pastikan Docker sudah berjalan.

Khusus apabila terdapat kendala Docker Context
pada WSL Ubuntu:

```bash
export DOCKER_CONTEXT=default
```

### 5.1 Menjalankan container

```bash
docker compose up -d
docker compose ps
```

### 5.2 Data Ingestion

```bash
bash scripts/load_staging.sh
```

Hasil ingestion:

- stg_service_requests: 1500 baris.
- stg_unit_mapping: 6 baris.

### 5.3 Data Cleaning

```bash
docker compose exec -T db psql -U postgres -v ON_ERROR_STOP=1 -f /sql/01_clean.sql
```

### 5.4 Dimensional Modeling

```bash
docker compose exec -T db psql -U postgres -v ON_ERROR_STOP=1 -f /sql/02_dim.sql
```

### 5.5 Fact Table

```bash
docker compose exec -T db psql -U postgres -v ON_ERROR_STOP=1 -f /sql/03_fact.sql
```

### 5.6 Data Validation

```bash
docker compose exec -T db psql -U postgres -v ON_ERROR_STOP=1 -f /sql/04_validation.sql
```

### 5.7 Pemeriksaan Database

Database dapat diperiksa melalui Adminer:

http://127.0.0.1:8080

Gunakan konfigurasi koneksi lokal yang terdapat
pada Docker Compose.


## 6. Keputusan Data Cleaning

### 6.1 Deduplikasi Data

Data staging memiliki 1500 baris dengan 1450 request_id
unik. Pemeriksaan SELECT DISTINCT menunjukkan terdapat
50 baris duplikat identik.

Deduplikasi menggunakan ROW_NUMBER() dengan
PARTITION BY request_id dan mempertahankan rn = 1.

Metode ini dipilih karena seluruh duplikat pada dataset
merupakan baris identik. Tidak ditemukan konflik isi
antarbaris dengan request_id yang sama.

### 6.2 Standardisasi Status

Ditemukan 9 variasi penulisan status pada data mentah.

Fungsi LOWER(TRIM(status)) digunakan untuk menghilangkan
spasi di awal dan akhir serta menyeragamkan kapitalisasi.

Hasil setelah cleaning:

| Status | Jumlah |
|---|---:|
| selesai | 1129 |
| diproses | 198 |
| ditolak | 123 |
| Total | 1450 |

### 6.3 Penanganan NULL

Tanggal penyelesaian yang kosong dipertahankan sebagai
NULL karena permohonan masih dalam proses.

Nilai NULL tidak diganti dengan angka nol atau tanggal
buatan agar tidak menyebabkan kesalahan analisis durasi.

### 6.4 Konversi Tipe Data

Kolom date_received dan date_completed dikonversi
dari TEXT menjadi DATE.

Konversi ini memungkinkan validasi tanggal dan
perhitungan selisih waktu pemrosesan.

Data staging tetap dipertahankan tanpa perubahan.

## 7. Dimensional Modeling

Model Data Warehouse menggunakan Star Schema dengan
dua tabel dimensi dan satu tabel fakta.

| Tabel | Jumlah baris | Primary Key |
|---|---:|---|
| dim_unit | 6 | unit_key |
| dim_service_type | 5 | service_type_key |
| fact_service_request | 1450 | request_id |

### 7.1 Dimensi Unit dan SCD Type 2

Dimensi unit menggunakan Slowly Changing Dimension
Type 2 untuk mempertahankan riwayat perubahan nama
unit organisasi.

Terdapat 5 kode unit organisasi dan 6 versi unit.

Perubahan terjadi pada unit U05:

| unit_key | Nama unit | valid_from | valid_to | is_current |
|---:|---|---|---|---|
| 5 | Pusat Data dan Informasi | 2024-01-01 | 2024-06-30 | false |
| 6 | Pusat Data dan Teknologi Informasi | 2024-07-01 | 9999-12-31 | true |

Setiap versi memiliki surrogate key yang berbeda
meskipun kode unitnya sama.

Temporal JOIN menggunakan nama unit dan tanggal
penerimaan yang berada dalam periode valid_from
sampai valid_to.

Hasil pencocokan historis U05:

- Versi lama: 153 permohonan.
- Versi baru: 154 permohonan.

Total: 307 permohonan.

### 7.2 Dimensi Jenis Layanan

Dimensi jenis layanan memiliki 5 jenis layanan unik.
Setiap jenis layanan memiliki surrogate key.

SCD Type 2 tidak diterapkan karena dataset tidak
memiliki riwayat perubahan jenis layanan.

## 8. Fact Table

Tabel fact_service_request memiliki grain satu baris
untuk setiap permohonan layanan yang unik.

request_id digunakan sebagai Primary Key.

unit_key dan service_type_key digunakan sebagai
Foreign Key menuju tabel dimensi.

Measure utama adalah processing_days, yaitu:

processing_days = date_completed - date_received

Durasi dihitung dalam satuan hari kalender.

Permohonan ditolak yang memiliki tanggal penyelesaian
tetap dihitung karena proses telah berakhir.
Permohonan yang belum selesai memiliki durasi NULL.

LEFT JOIN digunakan bersama aturan NOT NULL pada
Foreign Key agar permohonan yang tidak memiliki
pasangan dimensi menyebabkan kegagalan pemuatan,
bukan hilang secara diam-diam.

Primary Key mencegah duplikasi request_id.
CHECK constraint mencegah durasi negatif.

Pemuatan Fact Table menggunakan metode full refresh
dalam transaksi database.

Pengujian eksekusi ulang menghasilkan jumlah yang sama,
yaitu 1450 baris dan 1450 request_id unik.

## 9. Hasil Validasi dan Analisis

### 9.1 Row Count per Layer

| Layer | Jumlah baris |
|---|---:|
| Staging | 1500 |
| Clean | 1450 |
| Fact | 1450 |

Sebanyak 50 baris duplikat dihilangkan saat cleaning.
Seluruh 1450 permohonan unik berhasil dimuat ke fact.

Pemeriksaan JOIN menunjukkan tidak ada permohonan
yang kehilangan pasangan dimensi atau mendapatkan
lebih dari satu pasangan.

Sebanyak 1252 permohonan memiliki durasi terisi
dan 198 permohonan memiliki durasi NULL.

Durasi minimum adalah 1 hari dan maksimum 20 hari.

### 9.2 Rata-rata Durasi Berdasarkan Unit

| Unit | Permohonan | Rata-rata hari |
|---|---:|---:|
| Biro Kepegawaian | 285 | 7.40 |
| Biro Keuangan | 218 | 7.03 |
| Pusat Data dan Teknologi Informasi | 154 | 7.00 |
| Biro Umum | 450 | 6.96 |
| Pusat Data dan Informasi | 153 | 6.88 |
| Biro Hukum | 190 | 6.82 |

Biro Umum memiliki volume permohonan terbanyak,
sedangkan Biro Kepegawaian memiliki rata-rata durasi
pemrosesan tertinggi.

### 9.3 Rata-rata Durasi Berdasarkan Jenis Layanan

| Jenis layanan | Permohonan | Rata-rata hari |
|---|---:|---:|
| Rekomendasi Izin | 303 | 12.32 |
| Pengaduan Layanan | 268 | 7.86 |
| Permohonan Informasi Publik | 305 | 6.78 |
| Permohonan Data | 276 | 4.98 |
| Legalisasi Dokumen | 298 | 3.05 |

Rekomendasi Izin memiliki rata-rata durasi terpanjang,
sedangkan Legalisasi Dokumen memiliki rata-rata
durasi terpendek.

Fungsi AVG hanya menghitung permohonan yang memiliki
processing_days tidak NULL.

## 10. Kesimpulan dan Keterbatasan

Data Warehouse berhasil dibangun melalui tahapan
ingestion, cleaning, dimensional modeling, fact loading,
dan validation menggunakan PostgreSQL.

Dari 1500 baris data mentah, diperoleh 1450 permohonan
unik tanpa kehilangan permohonan saat pemuatan fact.

Model SCD Type 2 mempertahankan riwayat perubahan
nama unit sehingga analisis historis dapat dilakukan.

Data Warehouse mendukung analisis durasi pemrosesan
berdasarkan unit organisasi dan jenis layanan.

Keterbatasan proyek:

- Dataset merupakan data simulasi tahun 2024.
- Durasi dihitung dalam hari kalender, bukan hari kerja.
- Data tidak menyediakan SLA setiap jenis layanan.
- Rata-rata durasi mencakup permohonan selesai dan ditolak
  yang memiliki tanggal penyelesaian.
- Riwayat SCD Type 2 dimuat dari mapping yang sudah tersedia,
  belum menerapkan deteksi perubahan dimensi secara otomatis.
- Full refresh sesuai untuk dataset kecil, tetapi incremental
  loading dapat dipertimbangkan untuk dataset berskala besar.

Hasil analisis merupakan bahan evaluasi awal dan bukan
penilaian kinerja organisasi secara menyeluruh.


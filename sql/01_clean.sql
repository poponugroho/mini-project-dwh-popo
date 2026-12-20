-- Tugas 3: bersihkan data staging menjadi clean_service_requests
-- Yang perlu ditangani (cari dulu buktinya dengan query!):
--   1. baris duplikat akibat input ulang
--   2. penulisan status yang berbeda-beda (selesai, Selesai, SELESAI, ...)
--   3. nilai kosong pada date_completed
--   4. tipe data: tanggal masih TEXT
-- Tulis alasan singkat setiap keputusan sebagai komentar.

-- DO Task 3: Data Cleaning
-- Profiling jumlah baris dan ID unik.
SELECT COUNT(*) AS total_baris,
       COUNT(DISTINCT request_id) AS total_unik
FROM stg_service_requests;

-- Memeriksa duplikasi identik.
SELECT COUNT(*) AS total_baris_berbeda
FROM (
    SELECT DISTINCT *
    FROM stg_service_requests
) AS data_unik;

-- Memeriksa variasi status asli.
SELECT QUOTE_NULLABLE(status) AS status_asli,
       COUNT(*) AS jumlah
FROM stg_service_requests
GROUP BY status;

-- Memeriksa tanggal penyelesaian kosong.
SELECT LOWER(TRIM(status)) AS status_standar,
       COUNT(*) AS jumlah_tanggal_kosong
FROM stg_service_requests
WHERE date_completed IS NULL
   OR TRIM(date_completed) = ''
GROUP BY LOWER(TRIM(status));

-- Memeriksa konversi tanggal dari TEXT ke DATE.
SELECT MIN(CAST(date_received AS DATE)) AS diterima_awal,
       MAX(CAST(date_received AS DATE)) AS diterima_akhir,
       MIN(CAST(NULLIF(TRIM(date_completed), '') AS DATE)) AS selesai_awal,
       MAX(CAST(NULLIF(TRIM(date_completed), '') AS DATE)) AS selesai_akhir
FROM stg_service_requests;

BEGIN;

-- Membuat ulang tabel clean tanpa mengubah staging.
DROP TABLE IF EXISTS clean_service_requests;

CREATE TABLE clean_service_requests AS
WITH ranked AS (
    -- Duplikat identik: pertahankan satu baris per request_id.
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY request_id
               ORDER BY request_id
           ) AS rn
    FROM stg_service_requests
)
SELECT
    request_id,
    unit_name,
    service_type,

    -- Konversi TEXT ke DATE untuk perhitungan durasi.
    CAST(date_received AS DATE) AS date_received,

    -- Permohonan belum selesai tetap dipertahankan dengan NULL.
    CAST(NULLIF(TRIM(date_completed), '') AS DATE)
        AS date_completed,

    -- Seragamkan kapitalisasi dan hilangkan spasi status.
    LOWER(TRIM(status)) AS status,

    submission_channel
FROM ranked
WHERE rn = 1;

-- Menjamin satu ID hanya muncul sekali.
ALTER TABLE clean_service_requests
ADD PRIMARY KEY (request_id);

COMMIT;

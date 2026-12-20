-- Task 6: Data Validation

-- Query 1: Row Count per Layer.
-- Memastikan jumlah data konsisten dari staging,
-- clean, hingga fact table.

SELECT
    'staging' AS layer,
    COUNT(*) AS total_baris
FROM stg_service_requests

UNION ALL

SELECT
    'clean' AS layer,
    COUNT(*) AS total_baris
FROM clean_service_requests

UNION ALL

SELECT
    'fact' AS layer,
    COUNT(*) AS total_baris
FROM fact_service_request;


-- Query 2: Average Processing Days by Unit.
-- Pertahankan versi nama historis unit.
-- AVG mengabaikan durasi NULL.

SELECT
    u.unit_code,
    u.unit_name,
    COUNT(*) AS total_permohonan,
    COUNT(f.processing_days) AS durasi_terisi,
    ROUND(AVG(f.processing_days), 2) AS rata_rata_hari
FROM fact_service_request AS f
JOIN dim_unit AS u
    ON f.unit_key = u.unit_key
GROUP BY
    u.unit_code,
    u.unit_name
ORDER BY rata_rata_hari DESC;


-- Query 3: Average Processing Days by Service Type.
-- Menganalisis durasi pemrosesan berdasarkan
-- masing-masing jenis layanan.

SELECT
    s.service_type,
    COUNT(*) AS total_permohonan,
    COUNT(f.processing_days) AS durasi_terisi,
    ROUND(AVG(f.processing_days), 2) AS rata_rata_hari
FROM fact_service_request AS f
JOIN dim_service_type AS s
    ON f.service_type_key = s.service_type_key
GROUP BY s.service_type
ORDER BY rata_rata_hari DESC;


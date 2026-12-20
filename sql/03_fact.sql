-- Task 5: Fact Table
-- Grain: satu baris untuk setiap permohonan unik.
-- Gunakan surrogate key dari kedua tabel dimensi.
-- Pertahankan riwayat unit dengan Temporal JOIN.
-- Hitung durasi pemrosesan dalam hari kalender.

BEGIN;

-- Membuat ulang tabel fact agar dapat dimuat berulang.
DROP TABLE IF EXISTS fact_service_request;

CREATE TABLE fact_service_request (
    request_id TEXT PRIMARY KEY,
    unit_key INTEGER NOT NULL
        REFERENCES dim_unit(unit_key),
    service_type_key INTEGER NOT NULL
        REFERENCES dim_service_type(service_type_key),
    date_received DATE NOT NULL,
    date_completed DATE,
    status TEXT NOT NULL,
    submission_channel TEXT,
    processing_days INTEGER,
    CHECK (processing_days >= 0)
);

-- Memuat data clean ke dalam fact table.
INSERT INTO fact_service_request (
    request_id,
    unit_key,
    service_type_key,
    date_received,
    date_completed,
    status,
    submission_channel,
    processing_days
)
SELECT
    c.request_id,
    u.unit_key,
    s.service_type_key,
    c.date_received,
    c.date_completed,
    c.status,
    c.submission_channel,

    -- NULL dipertahankan jika permohonan belum selesai.
    c.date_completed - c.date_received
        AS processing_days

FROM clean_service_requests AS c

-- Temporal JOIN untuk menjaga riwayat unit.
LEFT JOIN dim_unit AS u
    ON c.unit_name = u.unit_name
    AND c.date_received BETWEEN u.valid_from AND u.valid_to

-- JOIN dengan dimensi jenis layanan.
LEFT JOIN dim_service_type AS s
    ON c.service_type = s.service_type;

COMMIT;

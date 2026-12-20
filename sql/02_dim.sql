-- Tugas 4: tabel dimensi
--   dim_unit         : SCD Type 2, satu unit berganti nama di tengah periode
--                      (lihat stg_unit_mapping: valid_from, valid_to)
--   dim_service_type : satu baris per jenis layanan
-- Gunakan surrogate key.

-- DO Task 4: Dimensional Modeling

BEGIN;

-- Dimensi unit menggunakan SCD Type 2.
-- Setiap versi unit mempunyai surrogate key sendiri.
CREATE TABLE IF NOT EXISTS dim_unit (
    unit_key    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    unit_code   TEXT NOT NULL,
    unit_name   TEXT NOT NULL,
    parent_unit TEXT,
    valid_from  DATE NOT NULL,
    valid_to    DATE NOT NULL,
    is_current  BOOLEAN NOT NULL,
    UNIQUE (unit_code, valid_from),
    CHECK (valid_from <= valid_to)
);

-- Memuat seluruh versi historis dari unit mapping.
INSERT INTO dim_unit (
    unit_code,
    unit_name,
    parent_unit,
    valid_from,
    valid_to,
    is_current
)
SELECT
    unit_code,
    unit_name,
    parent_unit,
    CAST(valid_from AS DATE),
    CAST(valid_to AS DATE),
    CASE
        WHEN CAST(valid_to AS DATE) = DATE '9999-12-31'
        THEN TRUE
        ELSE FALSE
    END
FROM stg_unit_mapping
ORDER BY unit_code, CAST(valid_from AS DATE)
ON CONFLICT (unit_code, valid_from) DO NOTHING;

-- Dimensi jenis layanan.
CREATE TABLE IF NOT EXISTS dim_service_type (
    service_type_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_type TEXT NOT NULL UNIQUE
);

-- Memuat satu baris untuk setiap jenis layanan.
INSERT INTO dim_service_type (service_type)
SELECT DISTINCT service_type
FROM clean_service_requests
ORDER BY service_type
ON CONFLICT (service_type) DO NOTHING;

COMMIT;

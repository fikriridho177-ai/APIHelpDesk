-- Migration: Tambah tabel master geometri persil
-- Diperlukan: ekstensi PostGIS di database helpdeskasd
-- Jika PostGIS belum tersedia, migration ini akan gagal dengan pesan yang jelas.

-- Cek apakah PostGIS tersedia
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'postgis') THEN
        RAISE EXCEPTION 'Ekstensi PostGIS tidak ditemukan di database helpdeskasd. Hubungi DBA untuk mengaktifkan PostGIS terlebih dahulu.';
    END IF;
END $$;

-- Tabel master geometri persil
CREATE TABLE IF NOT EXISTS "MstPersilGeom" (
    "Id" SERIAL PRIMARY KEY,
    "Sumber" VARCHAR(50) NOT NULL, -- 'RSUP', 'GHS', 'RSTM'
    "KodePersil" VARCHAR(100) NOT NULL,
    "PersilId" VARCHAR(100),
    "NamaPersil" VARCHAR(200),
    "Komoditas" VARCHAR(100),
    "KodeWilayah" VARCHAR(50),
    "KodeAfdeling" VARCHAR(50),
    "KodeDivisi" VARCHAR(50),
    "JenisLahan" VARCHAR(100),
    "LuasHa" DECIMAL(18,4),
    "StatusLahan" VARCHAR(100),
    "Aktif" BOOLEAN DEFAULT TRUE,
    "Geom" geometry(MultiPolygon, 4326) NOT NULL,
    "Bbox" geometry(Polygon, 4326), -- Bounding box untuk indexing cepat
    "GeoJson" jsonb, -- GeoJSON lengkap (backup + atribut tambahan)
    "ImportedAt" TIMESTAMPTZ DEFAULT NOW(),
    "UpdatedAt" TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT "UQ_MstPersilGeom_SumberKode" UNIQUE ("Sumber", "KodePersil")
);

-- Index untuk pencarian cepat
CREATE INDEX IF NOT EXISTS "IX_MstPersilGeom_Sumber" ON "MstPersilGeom" ("Sumber");
CREATE INDEX IF NOT EXISTS "IX_MstPersilGeom_KodePersil" ON "MstPersilGeom" ("KodePersil");
CREATE INDEX IF NOT EXISTS "IX_MstPersilGeom_Geom" ON "MstPersilGeom" USING GIST ("Geom");
CREATE INDEX IF NOT EXISTS "IX_MstPersilGeom_Bbox" ON "MstPersilGeom" USING GIST ("Bbox");
CREATE INDEX IF NOT EXISTS "IX_MstPersilGeom_Aktif" ON "MstPersilGeom" ("Aktif") WHERE "Aktif" = TRUE;

-- Trigger untuk update UpdatedAt
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW."UpdatedAt" = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER "TRG_MstPersilGeom_UpdatedAt"
    BEFORE UPDATE ON "MstPersilGeom"
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

COMMENT ON TABLE "MstPersilGeom" IS 'Master geometri persil (polygon) dari GeoJSON RSUP/GHS/RSTM';
COMMENT ON COLUMN "MstPersilGeom"."Geom" IS 'Geometri polygon dalam EPSG:4326 (WGS84)';
COMMENT ON COLUMN "MstPersilGeom"."Bbox" IS 'Bounding box untuk indexing spasial cepat';
COMMENT ON COLUMN "MstPersilGeom"."GeoJson" IS 'GeoJSON lengkap termasuk atribut tambahan dari sumber';

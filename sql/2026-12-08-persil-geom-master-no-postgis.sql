-- Migration: Tambah tabel master geometri persil (TANPA PostGIS)
-- Alternatif jika PostGIS tidak tersedia di server
-- Geometri disimpan sebagai GeoJSON di kolom jsonb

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
    "GeoJson" jsonb NOT NULL, -- GeoJSON lengkap (geometry + properties)
    "BboxWest" DECIMAL(18,10), -- Bounding box untuk filtering cepat
    "BboxSouth" DECIMAL(18,10),
    "BboxEast" DECIMAL(18,10),
    "BboxNorth" DECIMAL(18,10),
    "ImportedAt" TIMESTAMPTZ DEFAULT NOW(),
    "UpdatedAt" TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT "UQ_MstPersilGeom_SumberKode" UNIQUE ("Sumber", "KodePersil")
);

-- Index untuk pencarian cepat
CREATE INDEX IF NOT EXISTS "IX_MstPersilGeom_Sumber" ON "MstPersilGeom" ("Sumber");
CREATE INDEX IF NOT EXISTS "IX_MstPersilGeom_KodePersil" ON "MstPersilGeom" ("KodePersil");
CREATE INDEX IF NOT EXISTS "IX_MstPersilGeom_Aktif" ON "MstPersilGeom" ("Aktif") WHERE "Aktif" = TRUE;
CREATE INDEX IF NOT EXISTS "IX_MstPersilGeom_Bbox" ON "MstPersilGeom" ("BboxWest", "BboxSouth", "BboxEast", "BboxNorth");

-- Trigger untuk update UpdatedAt
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW."UpdatedAt" = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

DROP TRIGGER IF EXISTS "TRG_MstPersilGeom_UpdatedAt" ON "MstPersilGeom";
CREATE TRIGGER "TRG_MstPersilGeom_UpdatedAt"
    BEFORE UPDATE ON "MstPersilGeom"
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

COMMENT ON TABLE "MstPersilGeom" IS 'Master geometri persil (polygon) dari GeoJSON RSUP/GHS/RSTM - versi tanpa PostGIS';
COMMENT ON COLUMN "MstPersilGeom"."GeoJson" IS 'GeoJSON lengkap termasuk geometry dan properties';
COMMENT ON COLUMN "MstPersilGeom"."BboxWest" IS 'Bounding box west untuk filtering spasial sederhana';

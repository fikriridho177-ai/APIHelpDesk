-- ============================================================================
-- 2026-12-15 — View ringkas untuk Portal IoT (mandiri, tidak menumpang WAD)
-- ============================================================================
-- LATAR
--   Portal IoT (/iot-management/dashboard-iot) menarik datanya dari
--   /api/iot/monitoring dan /api/iot/devices/{id}/history. Dua-duanya bertumpu
--   pada "vw_WadLoggerKalibrasi" (696.326 baris, 8,5 s) atau menggabung
--   TrnLoggerRawHdr x TrnLoggerRawDtl langsung (653.131 detail, 119 MB).
--   View "teroptimasi" warisan 2026-12-09 (vw_WadLoggerLatest 8,7 s,
--   vw_WadLoggerDaily 10,2 s) ternyata TIDAK dipakai C# dan tetap lambat
--   karena tidak membatasi rentang tanggal sama sekali.
--
--   Penyebab utama mahalnya: dua LATERAL per baris detail — satu mencari
--   MstKalibrasi yang berlaku, satu mem-pivot MstKalibrasiParameter
--   (SCALE/OFFSET/TIP_FACTOR) dengan GROUP BY. Kalibrasi itu tabel kecil
--   (152 + 286 baris) yang nilainya tetap sepanjang satu periode, jadi
--   tidak perlu dihitung ulang per baris sensor.
--
-- ATURAN DESAIN VIEW BARU
--   1. Semua view dibatasi jendela waktu (3 / 10 / 35 hari) supaya indeks
--      idx_TrnLoggerRawHdr_LoggerID_TanggalSensor_DESC dan
--      idx_TrnLoggerRawDtl_RawID_SensorParameterID terpakai.
--   2. Kunci relasi parameter adalah "SensorParameterID", BUKAN
--      "ParameterCode". ParameterCode tidak unik: TEMPERATURE dan HUMIDITY
--      masing-masing ada 3 baris (warisan cuaca lama, cuaca baru, raw), jadi
--      join berbasis kode berisiko mengalikan baris.
--   3. Kalibrasi diratakan sekali ke "vw_IotKalibrasiAktif" (<=152 baris) dan
--      untuk agregat harian diterapkan di ATAS hasil min/rata/max, bukan per
--      baris. Transformasi kalibrasi itu linear (nilai*scale + offset, dengan
--      tip factor untuk RAIN_TIP) sehingga min/rata/max bisa diturunkan
--      secara aljabar; bila scale negatif, min dan max bertukar.
--   4. Tanggal sensor dibatasi atas (now() + 10 menit). Logger AWLC-PKB-001
--      punya 2 header berusia 2035 (RTC rusak) yang membuat "data terakhir"
--      dan "umur data" selalu salah bila tidak dijepit.
--   5. Nilai di luar rentang fisik (StatusData='OUT_OF_RANGE', RawValue NULL)
--      tetap dihitung sebagai slot baca, tapi tidak masuk min/rata/max.
--   6. Dua sumber penanda dipisah karena artinya beda: "DitahanGuard" hanya
--      baris bertanda 'OUT_OF_RANGE:' di RawText (tulisan penjaga ingest
--      56a6d2d), "DiLuarRentang" semua StatusData='OUT_OF_RANGE' termasuk
--      penanda koreksi histori (NO-SIGNAL:, NO-ECHO:, COUNTER-JUMP:).
--
-- ISTILAH STATUS mengikuti IoT/IotMonitoringRules.cs: ONLINE sampai 2x interval,
-- TERTINGGAL sampai 6x interval, lebih dari itu OFFLINE.
--
-- BATAS: view saja. Tidak ada satu pun UPDATE/INSERT/DELETE di file ini.
-- ============================================================================

BEGIN;

SET TIME ZONE 'Asia/Jakarta';

-- Drop dulu: CREATE OR REPLACE VIEW tidak boleh mengubah nama/urutan kolom,
-- sementara pemisahan "DitahanGuard" dan "DiLuarRentang" (aturan 6) menambah
-- kolom di tengah daftar. Tidak ada objek lain yang bergantung pada vw_Iot*,
-- urutan drop tetap menghormati dependensi ke vw_IotKalibrasiAktif.
DROP VIEW IF EXISTS "vw_IotBacaTerakhir";
DROP VIEW IF EXISTS "vw_IotKualitasHarian";
DROP VIEW IF EXISTS "vw_IotParameterLogger";
DROP VIEW IF EXISTS "vw_IotFleet";
DROP VIEW IF EXISTS "vw_IotKalibrasiAktif";

-- ----------------------------------------------------------------------------
-- V0. Kalibrasi siap pakai: satu baris per (parameter, periode berlaku).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW "vw_IotKalibrasiAktif" AS
SELECT
    k."KalibrasiID",
    k."SensorParameterID",
    k."Versi",
    k."TipeKalibrasi",
    k."BerlakuMulai",
    COALESCE(k."BerlakuSampai", TIMESTAMPTZ '2099-12-31 00:00:00+00') AS "BerlakuSampai",
    COALESCE(MAX(CASE WHEN kp."NamaParameter" = 'SCALE'     THEN kp."NilaiParameter" END), 1) AS "ScaleValue",
    COALESCE(MAX(CASE WHEN kp."NamaParameter" = 'OFFSET'    THEN kp."NilaiParameter" END), 0) AS "OffsetValue",
    COALESCE(MAX(CASE WHEN kp."NamaParameter" = 'TIP_FACTOR' THEN kp."NilaiParameter" END), 1) AS "TipFactor"
FROM "MstKalibrasi" k
LEFT JOIN "MstKalibrasiParameter" kp ON kp."KalibrasiID" = k."KalibrasiID"
GROUP BY k."KalibrasiID", k."SensorParameterID", k."Versi", k."TipeKalibrasi",
         k."BerlakuMulai", k."BerlakuSampai";

-- ----------------------------------------------------------------------------
-- V1. Armada: satu baris per logger. Ini pengganti tabel "Perangkat Terbaru"
--     dan keempat kartu KPI /api/iot/monitoring.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW "vw_IotFleet" AS
WITH kini AS (SELECT now() AS ts),
hdr AS (
    SELECT
        h."LoggerID",
        max(h."TanggalSensor") AS sensor_terakhir,
        max(h."ReceivedAt")    AS masuk_terakhir,
        count(*)               AS header_jendela
    FROM "TrnLoggerRawHdr" h, kini k
    WHERE h."TanggalSensor" BETWEEN k.ts - INTERVAL '10 days' AND k.ts + INTERVAL '10 minutes'
    GROUP BY h."LoggerID"
),
dtl AS (
    SELECT
        h."LoggerID",
        count(*)::int AS baca_hari_ini,
        count(d."RawValue")::int bernilai_hari_ini,
        count(*) FILTER (WHERE d."StatusData" = 'OUT_OF_RANGE')::int di_luar_rentang_hari_ini,
        count(*) FILTER (WHERE starts_with(d."RawText", 'OUT_OF_RANGE:'))::int ditahan_guard_hari_ini
    FROM "TrnLoggerRawHdr" h
    JOIN "TrnLoggerRawDtl" d ON d."RawID" = h."RawID"
    WHERE (h."TanggalSensor" AT TIME ZONE 'Asia/Jakarta')::date
          = ((SELECT ts FROM kini) AT TIME ZONE 'Asia/Jakarta')::date
      AND h."TanggalSensor" <= (SELECT ts FROM kini) + INTERVAL '10 minutes'
    GROUP BY h."LoggerID"
)
SELECT
    l."LoggerID",
    l."LoggerCode",
    l."NamaLogger",
    l."Lokasi",
    l."Latitude",
    l."Longitude",
    l."SourceType",
    l."Controller",
    l."Communication",
    l."IntervalMenit",
    l."Aktif",
    to_char(h.sensor_terakhir AT TIME ZONE 'Asia/Jakarta', 'YYYY-MM-DD HH24:MI') AS "SensorTerakhir",
    round(EXTRACT(EPOCH FROM (k.ts - h.sensor_terakhir)) / 60)::int              AS "UmurMenit",
    CASE
        WHEN l."Aktif" = FALSE THEN 'NONAKTIF'
        WHEN h.sensor_terakhir IS NULL THEN 'TIDAK_ADA_DATA'
        WHEN EXTRACT(EPOCH FROM (k.ts - h.sensor_terakhir)) / 60 <= 2 * l."IntervalMenit" THEN 'ONLINE'
        WHEN EXTRACT(EPOCH FROM (k.ts - h.sensor_terakhir)) / 60 <= 6 * l."IntervalMenit" THEN 'TERTINGGAL'
        ELSE 'OFFLINE'
    END AS "StatusKonektivitas",
    COALESCE(d.baca_hari_ini, 0)      AS "BacaHariIni",
    COALESCE(d.bernilai_hari_ini, 0)  AS "BernilaiHariIni",
    COALESCE(d.ditahan_guard_hari_ini, 0)   AS "DitahanGuardHariIni",
    COALESCE(d.di_luar_rentang_hari_ini, 0) AS "DiLuarRentangHariIni",
    COALESCE(h.header_jendela, 0)     AS "Header10Hari",
    a."DeviceId"      AS "AgentDeviceId",
    a."Platform"      AS "AgentPlatform",
    a."LastFirmwareVersion" AS "FirmwareTerakhir",
    a."LastRssi"      AS "AgentRssi",
    a."LastBatteryVolt" AS "AgentBaterai",
    to_char(a."LastSeenAt" AT TIME ZONE 'Asia/Jakarta', 'YYYY-MM-DD HH24:MI') AS "AgentTerlihat",
    s."RSSI"          AS "StatusRssi",
    s."WiFiConnected" AS "StatusWifi",
    s."MQTTConnected" AS "StatusMqtt",
    s."UptimeSec"     AS "StatusUptimeDetik",
    s."FreeHeap"      AS "StatusHeapBebas"
FROM "MstLogger" l
CROSS JOIN kini k
LEFT JOIN hdr h            ON h."LoggerID" = l."LoggerID"
LEFT JOIN dtl d            ON d."LoggerID" = l."LoggerID"
LEFT JOIN "MstIotDeviceAgent" a ON a."LoggerID" = l."LoggerID" AND a."IsActive" = TRUE
LEFT JOIN "TrnLoggerStatus" s   ON s."StatusID" = (
    SELECT s2."StatusID" FROM "TrnLoggerStatus" s2
    WHERE s2."LoggerID" = l."LoggerID" ORDER BY s2."Tanggal" DESC LIMIT 1
)
ORDER BY l."LoggerID";

-- ----------------------------------------------------------------------------
-- V2. Baca terakhir per (logger, parameter). Pengganti vw_WadLoggerLatest.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW "vw_IotBacaTerakhir" AS
WITH terbaru AS (
    SELECT DISTINCT ON (h."LoggerID", d."SensorParameterID")
        h."LoggerID",
        d."SensorParameterID",
        h."RawID",
        h."TanggalSensor",
        h."ReceivedAt",
        d."RawValue",
        d."RawText",
        d."StatusData"
    FROM "TrnLoggerRawHdr" h
    JOIN "TrnLoggerRawDtl" d ON d."RawID" = h."RawID"
    WHERE h."TanggalSensor" BETWEEN now() - INTERVAL '3 days' AND now() + INTERVAL '10 minutes'
    ORDER BY h."LoggerID", d."SensorParameterID", h."TanggalSensor" DESC
)
SELECT
    l."LoggerID",
    l."LoggerCode",
    l."NamaLogger",
    l."SourceType",
    p."SensorParameterID",
    p."ParameterCode",
    p."NamaParameter",
    p."RawUnit",
    p."OutputUnit",
    to_char(t."TanggalSensor" AT TIME ZONE 'Asia/Jakarta', 'YYYY-MM-DD HH24:MI') AS "Sensor",
    t."RawValue"  AS "NilaiMentah",
    t."RawText"   AS "TeksMentah",
    t."StatusData" AS "StatusAlat",
    CASE
        WHEN kc."KalibrasiID" IS NULL OR t."RawValue" IS NULL THEN NULL
        WHEN p."ParameterCode" = 'RAIN_TIP'
            THEN t."RawValue" * kc."TipFactor" * kc."ScaleValue" + kc."OffsetValue"
        ELSE t."RawValue" * kc."ScaleValue" + kc."OffsetValue"
    END AS "NilaiKalibrasi",
    kc."Versi" AS "VersiKalibrasi",
    CASE
        WHEN kc."KalibrasiID" IS NULL THEN 'TANPA_KALIBRASI'
        WHEN t."RawValue" IS NULL THEN 'RAW_NULL'
        ELSE 'OK'
    END AS "StatusKalibrasi",
    round(EXTRACT(EPOCH FROM (now() - t."TanggalSensor")) / 60)::int AS "UmurMenit"
FROM terbaru t
JOIN "MstLogger" l          ON l."LoggerID" = t."LoggerID"
JOIN "MstSensorParameter" p ON p."SensorParameterID" = t."SensorParameterID"
LEFT JOIN LATERAL (
    SELECT k.* FROM "vw_IotKalibrasiAktif" k
    WHERE k."SensorParameterID" = t."SensorParameterID"
      AND k."BerlakuMulai" <= t."TanggalSensor"
      AND k."BerlakuSampai" >= t."TanggalSensor"
    ORDER BY k."BerlakuMulai" DESC, k."Versi" DESC
    LIMIT 1
) kc ON TRUE;

-- ----------------------------------------------------------------------------
-- V3. Mutu harian per (logger, parameter) untuk 35 hari terakhir.
--     Kalibrasi diterapkan pada hasil agregat (transformasi linear), bukan per
--     baris; scale negatif membalik min dan max.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW "vw_IotKualitasHarian" AS
WITH agg AS (
    SELECT
        h."LoggerID",
        d."SensorParameterID",
        (h."TanggalSensor" AT TIME ZONE 'Asia/Jakarta')::date AS "TanggalData",
        max(h."TanggalSensor") AS "AkhirHari",
        count(*)::int            AS jumlah_baca,
        count(d."RawValue")::int AS bernilai,
        count(*) FILTER (WHERE d."StatusData" = 'OUT_OF_RANGE')::int AS di_luar_rentang,
        count(*) FILTER (WHERE starts_with(d."RawText", 'OUT_OF_RANGE:'))::int AS ditahan_guard,
        min(d."RawValue") AS min_mentah,
        avg(d."RawValue") AS rata_mentah,
        max(d."RawValue") AS max_mentah
    FROM "TrnLoggerRawHdr" h
    JOIN "TrnLoggerRawDtl" d ON d."RawID" = h."RawID"
    WHERE h."TanggalSensor" BETWEEN now() - INTERVAL '35 days' AND now() + INTERVAL '10 minutes'
    GROUP BY h."LoggerID", d."SensorParameterID",
             (h."TanggalSensor" AT TIME ZONE 'Asia/Jakarta')::date
)
SELECT
    l."LoggerID",
    l."LoggerCode",
    l."NamaLogger",
    l."SourceType",
    l."IntervalMenit",
    p."ParameterCode",
    p."NamaParameter",
    p."OutputUnit",
    a."TanggalData",
    a.jumlah_baca  AS "JumlahBaca",
    a.bernilai     AS "Bernilai",
    a.ditahan_guard   AS "DitahanGuard",
    a.di_luar_rentang AS "DiLuarRentang",
    round(1440.0 / NULLIF(l."IntervalMenit", 0), 1) AS "SlotHarapan",
    a.min_mentah::numeric(18,4) AS "MinMentah",
    a.rata_mentah::numeric(18,4) AS "RataMentah",
    a.max_mentah::numeric(18,4) AS "MaxMentah",
    CASE WHEN kc."ScaleValue" IS NULL OR a.bernilai = 0 THEN NULL
         WHEN kc."ScaleValue" < 0 THEN a.max_mentah * kc."TipFactor" * kc."ScaleValue" + kc."OffsetValue"
         ELSE a.min_mentah * kc."TipFactor" * kc."ScaleValue" + kc."OffsetValue"
    END::numeric(18,4) AS "MinKalibrasi",
    CASE WHEN kc."ScaleValue" IS NULL OR a.bernilai = 0 THEN NULL
         ELSE a.rata_mentah * kc."TipFactor" * kc."ScaleValue" + kc."OffsetValue"
    END::numeric(18,4) AS "RataKalibrasi",
    CASE WHEN kc."ScaleValue" IS NULL OR a.bernilai = 0 THEN NULL
         WHEN kc."ScaleValue" < 0 THEN a.min_mentah * kc."TipFactor" * kc."ScaleValue" + kc."OffsetValue"
         ELSE a.max_mentah * kc."TipFactor" * kc."ScaleValue" + kc."OffsetValue"
    END::numeric(18,4) AS "MaxKalibrasi",
    CASE WHEN kc."KalibrasiID" IS NULL THEN 'TANPA_KALIBRASI' ELSE 'OK' END AS "StatusKalibrasi"
FROM agg a
JOIN "MstLogger" l          ON l."LoggerID" = a."LoggerID"
JOIN "MstSensorParameter" p ON p."SensorParameterID" = a."SensorParameterID"
LEFT JOIN LATERAL (
    SELECT k.* FROM "vw_IotKalibrasiAktif" k
    WHERE k."SensorParameterID" = a."SensorParameterID"
      AND k."BerlakuMulai" <= a."AkhirHari"
      AND k."BerlakuSampai" >= a."AkhirHari"
    ORDER BY k."BerlakuMulai" DESC, k."Versi" DESC
    LIMIT 1
) kc ON TRUE;

-- ----------------------------------------------------------------------------
-- V4. Katalog parameter per logger ( kunci SensorParameterID ).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW "vw_IotParameterLogger" AS
SELECT
    l."LoggerID",
    l."LoggerCode",
    l."SourceType",
    p."SensorParameterID",
    p."ParameterCode",
    p."NamaParameter",
    p."JenisParameter",
    p."RawUnit",
    p."OutputUnit",
    p."Aktif" AS "ParameterAktif",
    s."NamaSensor",
    s."Merk",
    s."Interface",
    EXISTS (SELECT 1 FROM "vw_IotKalibrasiAktif" k
            WHERE k."SensorParameterID" = p."SensorParameterID") AS "PunyaKalibrasi"
FROM "MstLogger" l
JOIN "MstSensor" s            ON s."LoggerID" = l."LoggerID"
JOIN "MstSensorParameter" p   ON p."SensorID" = s."SensorID"
ORDER BY l."LoggerID", p."ParameterCode";

COMMIT;

-- ============================================================================
-- CATATAN VERIFIKASI (diisi setelah eksekusi)
-- ============================================================================
-- KERING JALAN 2026-12-15 ~14:08 WIB di helpdeskasd (produksi), seluruh file
-- dibungkus BEGIN ... ROLLBACK sehingga tidak ada objek yang tertinggal
-- (ROLLBACK 0,635 ms; pg_class sesudah: 0 view vw_Iot*). ON_ERROR_STOP=1, EXIT=0.
-- Jumlah baris sumber saat itu: TrnLoggerRawHdr 95.065, TrnLoggerRawDtl 653.131.
--   vw_IotKalibrasiAktif   154 baris   1,6 ms
--   vw_IotFleet              8 baris    98 ms
--   vw_IotBacaTerakhir      71 baris    34 ms (terfilter parameter 49 ms)
--   vw_IotKualitasHarian 1.965 baris   280 ms
--   vw_IotParameterLogger   86 baris  1,325 ms  (koma = desimal, semua di bawah 2 ms)
-- Pembanding view lama, dihitung count(*) atas SELURUH view (scan penuh, tanpa
-- batas tanggal), 2026-12-15 14:44 WIB, cache panas:
--   vw_WadLoggerDaily        6.121 baris  10,275 DETIK -> vw_IotKualitasHarian  271 ms (38x)
--   vw_WadLoggerLatest          72 baris   9,017 DETIK -> vw_IotBacaTerakhir     44 ms (204x)
--   vw_WadLoggerKalibrasi  653.131 baris   9,125 DETIK -> vw_IotFleet            2 ms (4.500x)
-- Catatan penting: view lama hanya lambat bila discan penuh. Query yang sudah
-- digembok RawID/RawDtlID tetap murah — GET /api/iot/monitoring (LATERAL header
-- + LEFT JOIN vw_WadLoggerKalibrasi ON RawID) terukur 11,7 ms, dan
-- GET /api/iot/devices/{id}/parameters 121,6 ms. Jadi kecepatan halaman IoT
-- tidak ditentukan view ini; view baru berguna untuk jalur yang memang butuh
-- agregat penuh (grid mutu, daftar fleet), bukan untuk mengganti query terindeks.
-- Angka cocok: 8 baris pembanding TMAK_DISTANCE 2026-12-10..12-15 untuk
-- AWLC-PKB-001/002 punya JumlahBaca, MinKalibrasi, RataKalibrasi, MaxKalibrasi
-- identik dengan vw_WadLoggerDaily (contoh AWLC-PKB-001 12-13: 288 / -67,46 /
-- -36,66 / -18,56). Bukti kalibrasi linear di atas agregat (dengan pertukaran
-- min<->max saat SCALE negatif) setara dengan kalibrasi per baris.
-- vw_IotFleet memakai jepit "TanggalSensor <= now() + 10 menit" sehingga 2
-- header 2035 milik AWLC-PKB-001 tidak lagi menjadi "data terakhir".
-- DitahanGuardHariIni dan "DiLuarRentang" sengaja dua kolom: penjaga ingest
-- (56a6d2d) belum menghasilkan barisnya sendiri, semua penanda OUT_OF_RANGE
-- hari ini berasal dari koreksi histori.
--
-- ASLI DIJALANKAN 2026-12-15 14:31 WIB di helpdeskasd (produksi), BEGIN ...
-- COMMIT, ON_ERROR_STOP=1, EXIT=0 (5 DROP VIEW + 5 CREATE VIEW). pg_class
-- sesudah: 5 relasi relkind='v' bernama vw_Iot*. Diukur setelah pemisahan
-- kolom penjaga:
--   vw_IotKalibrasiAktif   154 baris   0,922 ms
--   vw_IotFleet              8 baris   3,567 ms
--   vw_IotBacaTerakhir      71 baris  33,894 ms
--   vw_IotKualitasHarian 1.965 baris 275,900 ms
--   vw_IotParameterLogger   86 baris  1,546 ms
-- Bukti pemisahan sumber penanda pada vw_IotFleet 14:31 WIB: jumlah
-- DiLuarRentangHariIni = 14 (GHS-LPA-01 1, RSUP-LPA-01 2, RSUP-LPA-02 11)
-- sedangkan DitahanGuardHariIni = 0 untuk delapan logger. 14 baris itu
-- diterima 05:30-13:00 WIB dan RawText-nya diawali NO-SIGNAL:, bukan
-- 'OUT_OF_RANGE:' (query pengelompokan provenance: 1 baris hasil
-- 'koreksi_manual', 0 baris 'guard_ingest'). Delapan logger berstatus ONLINE,
-- UmurMenit 1-26, tanpa baris 2035 yang lolos ke "SensorTerakhir".

-- ROLLBACK:
--   DROP VIEW IF EXISTS "vw_IotParameterLogger";
--   DROP VIEW IF EXISTS "vw_IotKualitasHarian";
--   DROP VIEW IF EXISTS "vw_IotBacaTerakhir";
--   DROP VIEW IF EXISTS "vw_IotFleet";
--   DROP VIEW IF EXISTS "vw_IotKalibrasiAktif";

-- ============================================================================
-- SYNC: TrnIotDeviceReport -> TrnLoggerRawHdr/Dtl + TrnLoggerStatus
-- Device   : AWLCR-ESP32-001  ->  LoggerCode AWLC-PKB-002
-- Tanggal  : 2026-12-14
-- Target   : PostgreSQL helpdeskasd @ 192.168.9.7:5432
--
-- MENGAPA SKRIP INI ADA
--   MQTT bridge produksi SUDAH menyimpan tiap telemetri ESP32 sebagai baris
--   "mqtt-telemetry" di TrnIotDeviceReport (jalur control plane, tidak butuh
--   LegacyLoggerMap). Yang belum ada hanya penulis ke tabel raw logger, dan
--   dua kandidat penulisnya sama-sama menyentuh sistem yang sedang jalan:
--     - IOT_LEGACY_LOGGER_MAP  -> butuh restart/redeploy API
--     - rule EMQX baru         -> butuh ubah konfigurasi broker
--   Skrip ini memindahkan isi report ke TrnLoggerRawHdr/Dtl murni dengan SQL,
--   jadi BE, FE, dan EMQX tidak disentuh sama sekali.
--
-- PRASYARAT
--   sql/2026-12-12-register-awlcr-esp32-001.sql sudah dijalankan
--   (MstLogger AWLC-PKB-002 Aktif + MstSensor + MstSensorParameter RAIN_TIP /
--   TMAK_DISTANCE + MstKalibrasi). Tanpa kalibrasi, vw_WadLoggerKalibrasi
--   memberi StatusKalibrasi 'TANPA_KALIBRASI' dan NilaiKalibrasi NULL.
--
-- KENAPA CONFLICT-UPSERT BIASA TIDAK BISA
--   TrnLoggerRawHdr/TrnLoggerRawDtl hanya punya unique index pada primary key,
--   tidak ada unique index (LoggerID, TanggalSensor) maupun
--   (RawID, SensorParameterID). Jadi dipakai pola UPDATE ... RETURNING lalu
--   INSERT ... WHERE NOT EXISTS, sama seperti LegacyLoggerDataStore.
--
-- KONVENSI TIMESTAMP
--   TanggalSensor = angka jam dinding WIB dari payload."ts", disimpan apa adaya
--   sebagai timestamptz (zone UTC). Ini persis yang dilakukan bridge .NET lewat
--   Npgsql untuk DateTime Kind=Unspecified, lihat baris Mega logger 1:
--   ts "14:55:00" -> TanggalSensor "14:55:00+00". Karena itu skrip memaksa
--   session timezone UTC supaya hasilnya tidak bergantung setting host.
--   ReceivedAt tetap waktu server (now()), bukan waktu device.
--
-- IDEMPOTENT
--   Boleh dijalankan berulang. Slot lama di-update dengan nilai yang sama,
--   slot baru menyusul. Slot masa depan akibat RTC glitch perangkat dilewati.
--   Bisa dijadwalkan (cron / Task Scheduler) supaya mendekati realtime.
-- ============================================================================

SET TIME ZONE 'UTC';

BEGIN;

-- ----------------------------------------------------------------------------
-- 1. Kumpulkan slot telemetri yang layak, satu baris per (logger, tanggal).
--    Kalau device mengirim ulang slot yang sama (mis. drain FIFO), ambil yang
--    paling baru diterima.
-- ----------------------------------------------------------------------------
CREATE TEMP TABLE _slot ON COMMIT DROP AS
SELECT DISTINCT ON (l."LoggerID", ts_val)
       l."LoggerID",
       ts_val                                             AS "TanggalSensor",
       r."PayloadJson"                                    AS pj,
       r."PayloadJson"::text                              AS payload_raw,
       concat('SQL SYNC ', a."DeviceId")                  AS ket,
       r."ReceivedAt"
FROM "TrnIotDeviceReport" r
JOIN "MstIotDeviceAgent"  a ON a."Id" = r."DeviceAgentId"
CROSS JOIN LATERAL unnest(
    CASE
        WHEN jsonb_typeof(r."PayloadJson" -> 'ts') = 'string'
             AND (r."PayloadJson" ->> 'ts')::text ~ '^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}:\d{2}'
        THEN ARRAY[(r."PayloadJson" ->> 'ts')::timestamp]
        ELSE ARRAY[]::timestamp[]
    END
) AS t(ts_val)
JOIN "MstLogger" l ON l."LoggerCode" = 'AWLC-PKB-002' AND l."Aktif" = TRUE
WHERE a."DeviceId" = 'AWLCR-ESP32-001'
  AND r."Kind" = 'mqtt-telemetry'
  AND ts_val >= '2020-01-01'
  -- ts_val adalah jam dinding WIB; kurangi 7 jam dulu supaya bisa dibandingkan
  -- dengan now() (session dipaksa UTC di atas). Langsung membandingkan ts_val
  -- dengan now() akan membuang SEMUA slot hari ini sebagai "masa depan".
  AND ts_val - INTERVAL '7 hours' < now() + INTERVAL '1 hour'
ORDER BY l."LoggerID", ts_val, r."ReceivedAt" DESC;

-- ----------------------------------------------------------------------------
-- 2. Header: update bila slot sudah ada, insert bila belum.
-- ----------------------------------------------------------------------------
WITH upd AS (
    UPDATE "TrnLoggerRawHdr" h
    SET "Ket" = s.ket, "PayloadRaw" = s.payload_raw
    FROM _slot s
    WHERE h."LoggerID" = s."LoggerID"
      AND h."TanggalSensor" = s."TanggalSensor"
    RETURNING h."RawID", h."LoggerID", h."TanggalSensor"
)
INSERT INTO "TrnLoggerRawHdr"
    ("LoggerID", "TanggalSensor", "ReceivedAt", "Ket", "PayloadRaw")
SELECT s."LoggerID", s."TanggalSensor", s."ReceivedAt", s.ket, s.payload_raw
FROM _slot s
WHERE NOT EXISTS (
    SELECT 1 FROM upd u
    WHERE u."LoggerID" = s."LoggerID"
      AND u."TanggalSensor" = s."TanggalSensor"
);

-- ----------------------------------------------------------------------------
-- 3. Petakan slot ke header yang berlaku. Kalau ternyata ada duplikat header
--    lama untuk satu slot, pakai RawID terkecil supaya tidak menulis dua kali.
-- ----------------------------------------------------------------------------
CREATE TEMP TABLE _hdr ON COMMIT DROP AS
SELECT s."LoggerID", s."TanggalSensor", s.pj, s.ket,
       MIN(h."RawID") AS "RawID"
FROM _slot s
JOIN "TrnLoggerRawHdr" h
  ON h."LoggerID" = s."LoggerID"
 AND h."TanggalSensor" = s."TanggalSensor"
GROUP BY s."LoggerID", s."TanggalSensor", s.pj, s.ket;

-- ----------------------------------------------------------------------------
-- 4. Detail RAIN_TIP  <- payload."tc" (jumlah pulsa; kalibrasi DB yang
--    mengalikan TIP_FACTOR).
-- ----------------------------------------------------------------------------
WITH tgt AS (
    SELECT hd."RawID", p."SensorParameterID",
           (hd.pj ->> 'tc')::numeric AS raw_value,
           'OK'::varchar             AS status_data
    FROM _hdr hd
    JOIN "MstSensor"        s ON s."LoggerID" = hd."LoggerID" AND s."Aktif" = TRUE
    JOIN "MstSensorParameter" p ON p."SensorID" = s."SensorID" AND p."Aktif" = TRUE
    WHERE p."ParameterCode" = 'RAIN_TIP'
      AND jsonb_typeof(hd.pj -> 'tc') = 'number'
),
upd AS (
    UPDATE "TrnLoggerRawDtl" d
    SET "RawValue" = t.raw_value, "RawText" = NULL, "StatusData" = t.status_data
    FROM tgt t
    WHERE d."RawID" = t."RawID"
      AND d."SensorParameterID" = t."SensorParameterID"
    RETURNING d."RawDtlID", d."RawID", d."SensorParameterID"
)
INSERT INTO "TrnLoggerRawDtl"
    ("RawID", "SensorParameterID", "RawValue", "RawText", "StatusData", "CreatedDate")
SELECT t."RawID", t."SensorParameterID", t.raw_value, NULL, t.status_data, now()
FROM tgt t
WHERE NOT EXISTS (
    SELECT 1 FROM upd u
    WHERE u."RawID" = t."RawID" AND u."SensorParameterID" = t."SensorParameterID"
);

-- ----------------------------------------------------------------------------
-- 5. Detail TMAK_DISTANCE <- payload."ds". Firmware membuang key ini saat
--    jarak tidak valid, jadi tidak ada baris yang dibuat untuk slot itu.
-- ----------------------------------------------------------------------------
WITH tgt AS (
    SELECT hd."RawID", p."SensorParameterID",
           (hd.pj ->> 'ds')::numeric AS raw_value,
           'OK'::varchar             AS status_data
    FROM _hdr hd
    JOIN "MstSensor"        s ON s."LoggerID" = hd."LoggerID" AND s."Aktif" = TRUE
    JOIN "MstSensorParameter" p ON p."SensorID" = s."SensorID" AND p."Aktif" = TRUE
    WHERE p."ParameterCode" = 'TMAK_DISTANCE'
      AND jsonb_typeof(hd.pj -> 'ds') = 'number'
),
upd AS (
    UPDATE "TrnLoggerRawDtl" d
    SET "RawValue" = t.raw_value, "RawText" = NULL, "StatusData" = t.status_data
    FROM tgt t
    WHERE d."RawID" = t."RawID"
      AND d."SensorParameterID" = t."SensorParameterID"
    RETURNING d."RawDtlID", d."RawID", d."SensorParameterID"
)
INSERT INTO "TrnLoggerRawDtl"
    ("RawID", "SensorParameterID", "RawValue", "RawText", "StatusData", "CreatedDate")
SELECT t."RawID", t."SensorParameterID", t.raw_value, NULL, t.status_data, now()
FROM tgt t
WHERE NOT EXISTS (
    SELECT 1 FROM upd u
    WHERE u."RawID" = t."RawID" AND u."SensorParameterID" = t."SensorParameterID"
);

-- ----------------------------------------------------------------------------
-- 6. Status perangkat: satu baris per logger, diisi slot terbaru.
--    Sama seperti LegacyLoggerDataStore: update bila barisnya sudah ada,
--    insert bila belum (logger baru biasanya belum punya baris status).
-- ----------------------------------------------------------------------------
WITH newest AS (
    SELECT DISTINCT ON ("LoggerID") "LoggerID", "TanggalSensor", pj, ket
    FROM _hdr
    ORDER BY "LoggerID", "TanggalSensor" DESC
), upd AS (
    UPDATE "TrnLoggerStatus" st
    SET "Tanggal"      = n."TanggalSensor",
        "RSSI"         = CASE WHEN jsonb_typeof(n.pj -> 'rs') = 'number'
                              THEN (n.pj ->> 'rs')::int END,
        "WiFiConnected" = jsonb_typeof(n.pj -> 'rs') = 'number',
        "MQTTConnected" = TRUE,
        "UptimeSec"    = CASE WHEN jsonb_typeof(n.pj -> 'up') = 'number'
                              THEN (n.pj ->> 'up')::bigint END,
        "FreeHeap"     = CASE WHEN jsonb_typeof(n.pj -> 'fh') = 'number'
                              THEN (n.pj ->> 'fh')::bigint END,
        "Ket"          = n.ket
    FROM newest n
    WHERE st."LoggerID" = n."LoggerID"
    RETURNING st."LoggerID"
)
INSERT INTO "TrnLoggerStatus"
    ("LoggerID", "Tanggal", "RSSI", "WiFiConnected", "MQTTConnected",
     "UptimeSec", "FreeHeap", "Ket")
SELECT n."LoggerID", n."TanggalSensor",
       CASE WHEN jsonb_typeof(n.pj -> 'rs') = 'number' THEN (n.pj ->> 'rs')::int END,
       jsonb_typeof(n.pj -> 'rs') = 'number',
       TRUE,
       CASE WHEN jsonb_typeof(n.pj -> 'up') = 'number' THEN (n.pj ->> 'up')::bigint END,
       CASE WHEN jsonb_typeof(n.pj -> 'fh') = 'number' THEN (n.pj ->> 'fh')::bigint END,
       n.ket
FROM newest n
WHERE NOT EXISTS (SELECT 1 FROM upd u WHERE u."LoggerID" = n."LoggerID");

-- ----------------------------------------------------------------------------
-- 7. Ringkasan sebelum memutuskan COMMIT / ROLLBACK.
-- ----------------------------------------------------------------------------
SELECT count(*)                    AS slot_disinkron,
       min("TanggalSensor")        AS slot_terlama,
       max("TanggalSensor")        AS slot_terbaru
FROM _hdr;

COMMIT;

-- ============================================================================
-- VERIFIKASI (jalan sendiri, di luar transaksi)
-- ============================================================================

-- Raw yang baru masuk
SELECT h."RawID", to_char(h."TanggalSensor", 'YYYY-MM-DD HH24:MI') AS sensor,
       h."Ket", p."ParameterCode", d."RawValue", d."StatusData"
FROM "TrnLoggerRawHdr" h
JOIN "TrnLoggerRawDtl" d ON d."RawID" = h."RawID"
JOIN "MstSensorParameter" p ON p."SensorParameterID" = d."SensorParameterID"
WHERE h."LoggerID" = (SELECT "LoggerID" FROM "MstLogger" WHERE "LoggerCode" = 'AWLC-PKB-002')
ORDER BY h."TanggalSensor" DESC
LIMIT 10;

-- Angka yang dibaca laporan
SELECT to_char("TanggalSensor", 'YYYY-MM-DD HH24:MI') AS sensor,
       "ParameterCode", "RawValue", "TipFactor", "ScaleValue", "OffsetValue",
       "NilaiKalibrasi", "StatusKalibrasi"
FROM "vw_WadLoggerKalibrasi"
WHERE "LoggerCode" = 'AWLC-PKB-002'
ORDER BY "TanggalSensor" DESC
LIMIT 10;

-- ============================================================================
-- ROLLBACK kalau ada yang aneh. HANYA baris buatan skrip ini (Ket LIKE 'SQL %').
-- ============================================================================
-- BEGIN;
-- DELETE FROM "TrnLoggerRawDtl" WHERE "RawID" IN
--   (SELECT "RawID" FROM "TrnLoggerRawHdr"
--    WHERE "LoggerID" = (SELECT "LoggerID" FROM "MstLogger" WHERE "LoggerCode"='AWLC-PKB-002')
--      AND "Ket" LIKE 'SQL SYNC %');
-- DELETE FROM "TrnLoggerRawHdr"
--   WHERE "LoggerID" = (SELECT "LoggerID" FROM "MstLogger" WHERE "LoggerCode"='AWLC-PKB-002')
--     AND "Ket" LIKE 'SQL SYNC %';
-- UPDATE "TrnLoggerStatus" SET "Ket" = NULL, "Tanggal" = NULL, "RSSI" = NULL,
--        "WiFiConnected" = NULL, "MQTTConnected" = NULL, "UptimeSec" = NULL
--   WHERE "LoggerID" = (SELECT "LoggerID" FROM "MstLogger" WHERE "LoggerCode"='AWLC-PKB-002');
-- COMMIT;

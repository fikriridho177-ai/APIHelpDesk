const { Client } = require('pg');

(async () => {
    const pgClient = new Client({
        host: '192.168.9.7',
        port: 5432,
        database: 'helpdeskasd',
        user: 'adminpkb',
        password: '54mbu67',
    });
    await pgClient.connect();
    
    console.log('Creating optimized views...\n');
    
    // View 1: vw_WadDashboard
    try {
        await pgClient.query(`
            CREATE OR REPLACE VIEW "vw_WadDashboard" AS
            SELECT
                l."LoggerCode", l."NamaLogger", l."Lokasi", l."Latitude", l."Longitude",
                l."SourceType", l."IntervalMenit", l."Aktif",
                latest."TanggalSensor" AS "LastDataTime",
                latest."ReceivedAt" AS "LastReceivedTime",
                EXTRACT(EPOCH FROM (now() - latest."TanggalSensor"))::INTEGER AS "DataAgeSeconds",
                EXTRACT(EPOCH FROM (latest."ReceivedAt" - latest."TanggalSensor"))::INTEGER AS "DelayDetik",
                COALESCE(param_count.cnt, 0) AS "ParameterCount",
                CASE
                    WHEN latest."TanggalSensor" IS NULL THEN 'NO_DATA'
                    WHEN EXTRACT(EPOCH FROM (now() - latest."TanggalSensor")) > 3600 THEN 'STALE'
                    ELSE 'ACTIVE'
                END AS "Status"
            FROM "MstLogger" l
            LEFT JOIN LATERAL (
                SELECT "TanggalSensor", "ReceivedAt"
                FROM "TrnLoggerRawHdr"
                WHERE "LoggerID" = l."LoggerID"
                ORDER BY "TanggalSensor" DESC LIMIT 1
            ) latest ON TRUE
            LEFT JOIN (
                SELECT h."LoggerID", COUNT(DISTINCT d."SensorParameterID") as cnt
                FROM "TrnLoggerRawHdr" h
                INNER JOIN "TrnLoggerRawDtl" d ON d."RawID" = h."RawID"
                WHERE h."TanggalSensor" >= now() - INTERVAL '1 day'
                GROUP BY h."LoggerID"
            ) param_count ON param_count."LoggerID" = l."LoggerID"
            WHERE l."Aktif" = TRUE
        `);
        console.log('  OK vw_WadDashboard');
    } catch (e) { console.log('  FAIL vw_WadDashboard: ' + e.message.substring(0, 120)); }
    
    // View 2: vw_WadLoggerLatest
    try {
        await pgClient.query(`
            CREATE OR REPLACE VIEW "vw_WadLoggerLatest" AS
            SELECT DISTINCT ON (l."LoggerCode", sp."ParameterCode")
                l."LoggerCode", l."NamaLogger", l."Lokasi", l."SourceType",
                sp."ParameterCode", sp."NamaParameter", sp."OutputUnit" AS "Satuan",
                h."TanggalSensor" AS "WaktuData",
                d."RawValue" AS "NilaiMentah",
                CASE
                    WHEN k."KalibrasiID" IS NULL OR d."RawValue" IS NULL THEN NULL
                    WHEN sp."ParameterCode" = 'RAIN_TIP'
                        THEN d."RawValue" * COALESCE(p."TipFactor", 1) * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
                    ELSE d."RawValue" * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
                END AS "NilaiKalibrasi",
                EXTRACT(EPOCH FROM (now() - h."TanggalSensor"))::INTEGER AS "AgeSeconds"
            FROM "TrnLoggerRawHdr" h
            INNER JOIN "TrnLoggerRawDtl" d ON d."RawID" = h."RawID"
            INNER JOIN "MstLogger" l ON l."LoggerID" = h."LoggerID"
            INNER JOIN "MstSensorParameter" sp ON sp."SensorParameterID" = d."SensorParameterID"
            LEFT JOIN LATERAL (
                SELECT k1."KalibrasiID" FROM "MstKalibrasi" k1
                WHERE k1."SensorParameterID" = d."SensorParameterID"
                  AND k1."BerlakuMulai" <= h."TanggalSensor"
                  AND (k1."BerlakuSampai" IS NULL OR k1."BerlakuSampai" >= h."TanggalSensor")
                ORDER BY k1."BerlakuMulai" DESC LIMIT 1
            ) k ON TRUE
            LEFT JOIN LATERAL (
                SELECT
                    MAX(CASE WHEN kp."NamaParameter" = 'SCALE' THEN kp."NilaiParameter" END) AS "ScaleValue",
                    MAX(CASE WHEN kp."NamaParameter" = 'OFFSET' THEN kp."NilaiParameter" END) AS "OffsetValue",
                    MAX(CASE WHEN kp."NamaParameter" = 'TIP_FACTOR' THEN kp."NilaiParameter" END) AS "TipFactor"
                FROM "MstKalibrasiParameter" kp WHERE kp."KalibrasiID" = k."KalibrasiID"
            ) p ON TRUE
            WHERE l."Aktif" = TRUE
            ORDER BY l."LoggerCode", sp."ParameterCode", h."TanggalSensor" DESC
        `);
        console.log('  OK vw_WadLoggerLatest');
    } catch (e) { console.log('  FAIL vw_WadLoggerLatest: ' + e.message.substring(0, 120)); }
    
    // View 3: vw_WadVendorSummary
    try {
        await pgClient.query(`
            CREATE OR REPLACE VIEW "vw_WadVendorSummary" AS
            SELECT
                l."LoggerCode", l."NamaLogger", l."Lokasi", l."SourceType",
                MAX(CASE WHEN sp."ParameterCode" = 'TEMPERATURE' THEN d."RawValue" END) AS "Temperature",
                MAX(CASE WHEN sp."ParameterCode" = 'HUMIDITY' THEN d."RawValue" END) AS "Humidity",
                MAX(CASE WHEN sp."ParameterCode" = 'RAIN' THEN d."RawValue" END) AS "Rain",
                MAX(CASE WHEN sp."ParameterCode" = 'LPA_SM' THEN d."RawValue" END) AS "SoilMoisture",
                MAX(CASE WHEN sp."ParameterCode" = 'LPA_BOX_TEMP' THEN d."RawValue" END) AS "BoxTemperature",
                MAX(CASE WHEN sp."ParameterCode" = 'LPA_BOX_HUM' THEN d."RawValue" END) AS "BoxHumidity",
                MAX(CASE WHEN sp."ParameterCode" = 'LPA_RAIN_HOUR' THEN d."RawValue" END) AS "RainPerHour",
                MAX(CASE WHEN sp."ParameterCode" = 'WATER_TEMPERATURE' THEN d."RawValue" END) AS "WaterTemperature",
                MAX(CASE WHEN sp."ParameterCode" = 'PH' THEN d."RawValue" END) AS "PH",
                MAX(CASE WHEN sp."ParameterCode" = 'DO' THEN d."RawValue" END) AS "DissolvedOxygen",
                MAX(CASE WHEN sp."ParameterCode" = 'WIND_SPEED' THEN d."RawValue" END) AS "WindSpeed",
                MAX(CASE WHEN sp."ParameterCode" = 'PRESSURE' THEN d."RawValue" END) AS "Pressure",
                MAX(CASE WHEN sp."ParameterCode" = 'SOLAR' THEN d."RawValue" END) AS "SolarRadiation",
                MAX(h."TanggalSensor") AS "LastUpdate",
                EXTRACT(EPOCH FROM (now() - MAX(h."TanggalSensor")))::INTEGER AS "AgeSeconds"
            FROM (
                SELECT DISTINCT ON ("LoggerID") "LoggerID", "RawID", "TanggalSensor"
                FROM "TrnLoggerRawHdr" ORDER BY "LoggerID", "TanggalSensor" DESC
            ) latest
            INNER JOIN "TrnLoggerRawDtl" d ON d."RawID" = latest."RawID"
            INNER JOIN "MstLogger" l ON l."LoggerID" = latest."LoggerID"
            INNER JOIN "MstSensorParameter" sp ON sp."SensorParameterID" = d."SensorParameterID"
            INNER JOIN "TrnLoggerRawHdr" h ON h."RawID" = latest."RawID"
            WHERE l."Aktif" = TRUE AND l."SourceType" = 'VENDOR'
            GROUP BY l."LoggerCode", l."NamaLogger", l."Lokasi", l."SourceType"
        `);
        console.log('  OK vw_WadVendorSummary');
    } catch (e) { console.log('  FAIL vw_WadVendorSummary: ' + e.message.substring(0, 120)); }
    
    // View 4: vw_WadLoggerDaily
    try {
        await pgClient.query(`
            CREATE OR REPLACE VIEW "vw_WadLoggerDaily" AS
            SELECT
                l."LoggerCode", l."NamaLogger", l."Lokasi", l."SourceType",
                sp."ParameterCode", sp."NamaParameter", sp."OutputUnit" AS "Satuan",
                (h."TanggalSensor" AT TIME ZONE 'Asia/Jakarta')::date AS "TanggalData",
                COUNT(d."RawDtlID") AS "JumlahBaca",
                AVG(d."RawValue")::NUMERIC(18,4) AS "RataMentah",
                MIN(d."RawValue")::NUMERIC(18,4) AS "MinMentah",
                MAX(d."RawValue")::NUMERIC(18,4) AS "MaxMentah"
            FROM "TrnLoggerRawHdr" h
            INNER JOIN "TrnLoggerRawDtl" d ON d."RawID" = h."RawID"
            INNER JOIN "MstLogger" l ON l."LoggerID" = h."LoggerID"
            INNER JOIN "MstSensorParameter" sp ON sp."SensorParameterID" = d."SensorParameterID"
            WHERE l."Aktif" = TRUE
            GROUP BY l."LoggerCode", l."NamaLogger", l."Lokasi", l."SourceType",
                     sp."ParameterCode", sp."NamaParameter", sp."OutputUnit",
                     (h."TanggalSensor" AT TIME ZONE 'Asia/Jakarta')::date
        `);
        console.log('  OK vw_WadLoggerDaily');
    } catch (e) { console.log('  FAIL vw_WadLoggerDaily: ' + e.message.substring(0, 120)); }
    
    // Create index
    try {
        await pgClient.query(`CREATE INDEX IF NOT EXISTS "idx_TrnLoggerRawHdr_LoggerID_TanggalSensor_DESC" 
            ON "TrnLoggerRawHdr"("LoggerID", "TanggalSensor" DESC)`);
        console.log('  OK Index created');
    } catch (e) { console.log('  FAIL Index: ' + e.message.substring(0, 120)); }
    
    // Performance test
    console.log('\n=== Performance Test ===\n');
    
    for (const view of ['vw_WadDashboard', 'vw_WadLoggerLatest', 'vw_WadVendorSummary', 'vw_WadLoggerDaily']) {
        const start = Date.now();
        try {
            const result = await pgClient.query(`SELECT * FROM "${view}" LIMIT 50`);
            const elapsed = Date.now() - start;
            console.log(`${view}: ${result.rows.length} rows, ${elapsed}ms`);
        } catch (e) {
            console.log(`${view}: ERROR - ${e.message.substring(0, 80)}`);
        }
    }
    
    // Compare with old view
    console.log('\n=== Comparison with vw_WadLoggerKalibrasi ===\n');
    const start = Date.now();
    try {
        const result = await pgClient.query(`SELECT COUNT(*) as cnt FROM "vw_WadLoggerKalibrasi"`);
        console.log(`vw_WadLoggerKalibrasi: ${result.rows[0].cnt} total rows, ${Date.now() - start}ms`);
    } catch (e) {
        console.log(`vw_WadLoggerKalibrasi: ERROR - ${e.message.substring(0, 80)}`);
    }
    
    // Sample data from new views
    console.log('\n=== Sample: vw_WadDashboard ===');
    const dash = await pgClient.query('SELECT * FROM "vw_WadDashboard"');
    for (const row of dash.rows) {
        console.log(`  ${row.LoggerCode} | ${row.SourceType} | Status: ${row.Status} | Params: ${row.ParameterCount} | Age: ${row.DataAgeSeconds}s`);
    }
    
    console.log('\n=== Sample: vw_WadVendorSummary ===');
    const vendor = await pgClient.query('SELECT * FROM "vw_WadVendorSummary"');
    for (const row of vendor.rows) {
        console.log(`  ${row.LoggerCode} | ${row.Lokasi?.substring(0, 30)} | Temp: ${row.Temperature || '-'} | Hum: ${row.Humidity || '-'} | Age: ${row.AgeSeconds}s`);
    }
    
    await pgClient.end();
})();

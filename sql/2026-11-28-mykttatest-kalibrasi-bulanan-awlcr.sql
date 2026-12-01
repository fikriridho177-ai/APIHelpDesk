/* ============================================================================
   MyKTTATest / SQL Server
   Kalibrasi bulanan AWLCR (logger AWLC-PKB-001)
   ----------------------------------------------------------------------------
   Membuat baris MstKalibrasi + MstKalibrasiParameter per bulan:
     - BerlakuMulai  = tanggal 1 bulan, 00:00:00
     - BerlakuSampai = hari terakhir bulan, 23:59:59
     - Nilai parameter (SCALE/OFFSET/TIP_FACTOR) disalin dari baris kalibrasi
       terakhir (urutan BerlakuMulai DESC, Versi DESC) saat skrip dijalankan.
   Setiap bulan dapat diubah terpisah setelahnya; view vw_WadLoggerKalibrasi
   otomatis memakai baris dengan BerlakuMulai terbaru yang mencakup TanggalSensor.

   SIFAT: hanya INSERT, tidak UPDATE/DELETE. Aman dijalankan ulang
   (bulan yang sudah punya baris dengan BerlakuMulai sama akan dilewati).
   Baris kalibrasi lama (termasuk baris terbuka 2026-09-21) DIBIARKAN sebagai
   cadangan untuk tanggal di luar rentang bulanan.

   KalibrasiID dan ParameterKalibrasiID adalah IDENTITY; skrip tidak mengisi
   ID eksplisit. Versi baru = MAX(Versi) per parameter + urutan bulan, karena
   UQ_MstKalibrasi_Versi unik pada (SensorParameterID, Versi).
   ============================================================================ */

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @loggerId    int         = 1;            -- AWLC-PKB-001 (AWLCR)
DECLARE @fromMonth   date        = '2026-10-01'; -- bulan pertama
DECLARE @toMonth     date        = '2028-01-01'; -- eksklusif: Des 2027 bulan terakhir
DECLARE @createdBy   varchar(50) = 'ADMIN';

IF OBJECT_ID('tempdb..#Plan') IS NOT NULL DROP TABLE #Plan;
IF OBJECT_ID('tempdb..#Map')  IS NOT NULL DROP TABLE #Map;
CREATE TABLE #Plan (
    SensorParameterID int  NOT NULL,
    Versi             int  NOT NULL,
    Bulan             date NOT NULL
);
CREATE TABLE #Map (
    KalibrasiID       bigint NOT NULL,
    SensorParameterID int    NOT NULL,
    Bulan             date   NOT NULL
);

;WITH Months AS (
    SELECT @fromMonth AS Bulan
    UNION ALL
    SELECT DATEADD(month, 1, Bulan)
    FROM Months
    WHERE DATEADD(month, 1, Bulan) < @toMonth
),
Params AS (
    SELECT DISTINCT SP.SensorParameterID
    FROM dbo.MstSensorParameter AS SP
    INNER JOIN dbo.MstSensor AS S ON S.SensorID = SP.SensorID
    WHERE S.LoggerID = @loggerId
)
INSERT INTO #Plan (SensorParameterID, Versi, Bulan)
SELECT P.SensorParameterID,
       (SELECT MAX(K.Versi) FROM dbo.MstKalibrasi AS K
         WHERE K.SensorParameterID = P.SensorParameterID)
         + ROW_NUMBER() OVER (PARTITION BY P.SensorParameterID ORDER BY M.Bulan) AS Versi,
       M.Bulan
FROM Params AS P
CROSS JOIN Months AS M
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.MstKalibrasi AS K
    WHERE K.SensorParameterID = P.SensorParameterID
      AND K.BerlakuMulai = M.Bulan);

DECLARE @plannedRows int, @plannedMonths int;
SELECT @plannedRows = COUNT(*), @plannedMonths = COUNT(DISTINCT Bulan) FROM #Plan;
PRINT CONCAT('Rencana: ', @plannedRows, ' baris untuk ', @plannedMonths, ' bulan.');

BEGIN TRAN;

INSERT INTO dbo.MstKalibrasi
    (SensorParameterID, Versi, TipeKalibrasi, BerlakuMulai, BerlakuSampai,
     Aktif, Keterangan, CreatedBy, CreatedDate)
OUTPUT INSERTED.KalibrasiID, INSERTED.SensorParameterID, CAST(INSERTED.BerlakuMulai AS date)
    INTO #Map (KalibrasiID, SensorParameterID, Bulan)
SELECT N.SensorParameterID,
       N.Versi,
       'LINEAR',
       N.Bulan,
       DATEADD(second, -1, CAST(DATEADD(month, 1, N.Bulan) AS datetime2)),
       1,
       'Kalibrasi bulanan ' + CONVERT(varchar(7), N.Bulan, 126)
         + ' (nilai disalin dari kalibrasi terakhir)',
       @createdBy,
       SYSDATETIME()
FROM #Plan AS N;

INSERT INTO dbo.MstKalibrasiParameter
    (KalibrasiID, NamaParameter, NilaiParameter, Satuan, Keterangan)
SELECT M.KalibrasiID,
       Src.NamaParameter,
       Src.NilaiParameter,
       Src.Satuan,
       Src.Keterangan
FROM #Plan AS N
INNER JOIN #Map AS M
    ON M.SensorParameterID = N.SensorParameterID
   AND M.Bulan = N.Bulan
CROSS APPLY (
    SELECT KP.NamaParameter, KP.NilaiParameter, KP.Satuan, KP.Keterangan
    FROM dbo.MstKalibrasiParameter AS KP
    WHERE KP.KalibrasiID = (
        SELECT TOP (1) K2.KalibrasiID
        FROM dbo.MstKalibrasi AS K2
        WHERE K2.SensorParameterID = N.SensorParameterID
          AND K2.KalibrasiID NOT IN (SELECT KalibrasiID FROM #Map)
        ORDER BY K2.BerlakuMulai DESC, K2.Versi DESC)
) AS Src;

COMMIT;

/* ---------- Verifikasi ---------- */
PRINT 'Baris baru per parameter:';
SELECT SP.ParameterCode,
       COUNT(*) AS BulanBaru,
       MIN(M.Bulan) AS BulanAwal,
       MAX(M.Bulan) AS BulanAkhir,
       MIN(N.Versi) AS VersiAwal,
       MAX(N.Versi) AS VersiAkhir
FROM #Plan AS N
INNER JOIN #Map AS M
    ON M.SensorParameterID = N.SensorParameterID AND M.Bulan = N.Bulan
INNER JOIN dbo.MstSensorParameter AS SP ON SP.SensorParameterID = N.SensorParameterID
GROUP BY SP.ParameterCode
ORDER BY SP.ParameterCode;

PRINT 'Contoh baris baru (3 teratas):';
SELECT TOP (3)
       K.KalibrasiID, SP.ParameterCode, K.Versi,
       CONVERT(varchar(19), K.BerlakuMulai, 120)  AS BerlakuMulai,
       CONVERT(varchar(19), K.BerlakuSampai, 120) AS BerlakuSampai,
       K.Keterangan
FROM #Map AS M
INNER JOIN dbo.MstKalibrasi AS K ON K.KalibrasiID = M.KalibrasiID
INNER JOIN dbo.MstSensorParameter AS SP ON SP.SensorParameterID = K.SensorParameterID
ORDER BY K.KalibrasiID;

PRINT 'Nilai parameter tersalin (TMAK bulan pertama):';
SELECT TOP (4)
       SP.ParameterCode, K.Versi,
       CONVERT(varchar(19), K.BerlakuMulai, 120) AS BerlakuMulai,
       KP.NamaParameter, KP.NilaiParameter, KP.Satuan
FROM #Map AS M
INNER JOIN dbo.MstKalibrasi AS K ON K.KalibrasiID = M.KalibrasiID
INNER JOIN dbo.MstSensorParameter AS SP ON SP.SensorParameterID = K.SensorParameterID
INNER JOIN dbo.MstKalibrasiParameter AS KP ON KP.KalibrasiID = K.KalibrasiID
WHERE SP.ParameterCode = 'TMAK_DISTANCE'
  AND K.BerlakuMulai = (SELECT MIN(K2.BerlakuMulai) FROM dbo.MstKalibrasi AS K2
                        INNER JOIN #Map AS M2 ON M2.KalibrasiID = K2.KalibrasiID
                        WHERE K2.SensorParameterID = K.SensorParameterID)
ORDER BY KP.NamaParameter;

PRINT 'Kalibrasi terpilih oleh view untuk contoh tanggal (TMAK):';
SELECT X.TanggalContoh, V.KalibrasiID, V.VersiKalibrasi,
       CONVERT(varchar(19), V.KalibrasiBerlakuMulai, 120)  AS BerlakuMulai,
       CONVERT(varchar(19), V.KalibrasiBerlakuSampai, 120) AS BerlakuSampai,
       V.NilaiKalibrasi
FROM (VALUES (CAST('2026-10-15T00:00:00' AS datetime2)),
             (CAST('2026-11-15T00:00:00' AS datetime2)),
             (CAST('2026-12-15T00:00:00' AS datetime2)),
             (CAST('2027-06-15T00:00:00' AS datetime2))) AS X(TanggalContoh)
CROSS APPLY (
    SELECT TOP (1) V.KalibrasiID, V.VersiKalibrasi, V.KalibrasiBerlakuMulai,
           V.KalibrasiBerlakuSampai, V.NilaiKalibrasi
    FROM dbo.vw_WadLoggerKalibrasi AS V
    WHERE V.LoggerID = @loggerId
      AND V.ParameterCode = 'TMAK_DISTANCE'
      AND V.TanggalSensor = X.TanggalContoh
) AS V
ORDER BY X.TanggalContoh;
GO
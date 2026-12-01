/* ============================================================================
   MyKTTATest / SQL Server
   vw_WadLoggerKalibrasi
   ----------------------------------------------------------------------------
   Sumber : TrnLoggerRawHdr + TrnLoggerRawDtl + master logger/sensor/parameter
            + MstKalibrasi + MstKalibrasiParameter.
   Bukan sumber: TrnLoggerHasil / vwLoggerDataDetail.

   Nilai kalibrasi dihitung saat view dibaca. Perubahan SCALE/OFFSET/TIP_FACTOR
   atau periode kalibrasi langsung terlihat tanpa mengubah kode aplikasi.

   Rumus mengikuti sp_ProcessLoggerRaw:
     RAIN_TIP  : RawValue * COALESCE(TIP_FACTOR, 1)
     lainnya   : RawValue * COALESCE(SCALE, 1) + COALESCE(OFFSET, 0)

   Untuk TMAK dengan SCALE = -1, rumus tersebut berarti:
     TMAK = OFFSET - RAW
   dengan OFFSET = jarak vertikal sensor ke titik nol tanah, dan RAW = jarak
   sensor ke permukaan air. Nilai negatif berarti air di bawah titik nol.

   Pemilihan kalibrasi mengikuti processor:
     - BerlakuMulai <= TanggalSensor
     - BerlakuSampai IS NULL OR BerlakuSampai >= TanggalSensor
     - urut BerlakuMulai DESC, Versi DESC
     - Aktif sengaja tidak difilter agar identik dengan processor.

   Filter waktu: hanya TanggalSensor <= sekarang WIB (UTC+7), untuk membuang
   timestamp masa depan. Data stale tetap tampil; status online dinilai dari
   ReceivedAt/DelayDetik oleh aplikasi.

   CATATAN: jalankan sebagai DBA. Script ini hanya membuat view dan tidak
   mengubah tabel. MyKTTATest tetap read-only untuk aplikasi.
   ============================================================================ */

IF OBJECT_ID('dbo.vw_WadLoggerKalibrasi', 'V') IS NOT NULL
    DROP VIEW dbo.vw_WadLoggerKalibrasi;
GO

CREATE VIEW dbo.vw_WadLoggerKalibrasi
AS
SELECT
    H.RawID,
    H.LoggerID,
    L.LoggerCode,
    L.NamaLogger,
    L.Lokasi,
    L.Latitude,
    L.Longitude,
    L.SourceType,
    L.IntervalMenit,
    H.TanggalSensor,
    H.ReceivedAt,
    DATEDIFF(SECOND, H.TanggalSensor, H.ReceivedAt) AS DelayDetik,
    H.Ket AS KetRaw,
    S.SensorID,
    S.SensorCode,
    S.NamaSensor,
    SP.SensorParameterID,
    SP.ParameterCode,
    SP.NamaParameter,
    SP.JenisParameter,
    SP.RawUnit,
    SP.OutputUnit AS Satuan,
    D.RawDtlID,
    D.RawValue,
    D.StatusData,
    K.KalibrasiID,
    K.Versi AS VersiKalibrasi,
    K.TipeKalibrasi,
    K.BerlakuMulai AS KalibrasiBerlakuMulai,
    K.BerlakuSampai AS KalibrasiBerlakuSampai,
    K.Keterangan AS KeteranganKalibrasi,
    P.ScaleValue,
    P.OffsetValue,
    P.TipFactor,
    CAST(
        CASE
            WHEN K.KalibrasiID IS NULL OR D.RawValue IS NULL THEN NULL
            WHEN SP.ParameterCode = 'RAIN_TIP'
                THEN D.RawValue * COALESCE(P.TipFactor, 1)
            ELSE D.RawValue * COALESCE(P.ScaleValue, 1) + COALESCE(P.OffsetValue, 0)
        END AS decimal(18, 6)
    ) AS NilaiKalibrasi,
    CASE
        WHEN K.KalibrasiID IS NULL THEN 'TANPA_KALIBRASI'
        WHEN D.RawValue IS NULL THEN 'RAW_NULL'
        ELSE 'OK'
    END AS StatusKalibrasi
FROM dbo.TrnLoggerRawHdr AS H
INNER JOIN dbo.TrnLoggerRawDtl AS D
    ON D.RawID = H.RawID
INNER JOIN dbo.MstLogger AS L
    ON L.LoggerID = H.LoggerID
INNER JOIN dbo.MstSensorParameter AS SP
    ON SP.SensorParameterID = D.SensorParameterID
INNER JOIN dbo.MstSensor AS S
    ON S.SensorID = SP.SensorID
OUTER APPLY
(
    SELECT TOP (1)
        K1.KalibrasiID,
        K1.Versi,
        K1.TipeKalibrasi,
        K1.BerlakuMulai,
        K1.BerlakuSampai,
        K1.Keterangan
    FROM dbo.MstKalibrasi AS K1
    WHERE K1.SensorParameterID = D.SensorParameterID
      AND K1.BerlakuMulai <= H.TanggalSensor
      AND (K1.BerlakuSampai IS NULL OR K1.BerlakuSampai >= H.TanggalSensor)
    ORDER BY K1.BerlakuMulai DESC, K1.Versi DESC
) AS K
OUTER APPLY
(
    SELECT
        MAX(CASE WHEN KP.NamaParameter = 'SCALE' THEN KP.NilaiParameter END) AS ScaleValue,
        MAX(CASE WHEN KP.NamaParameter = 'OFFSET' THEN KP.NilaiParameter END) AS OffsetValue,
        MAX(CASE WHEN KP.NamaParameter = 'TIP_FACTOR' THEN KP.NilaiParameter END) AS TipFactor
    FROM dbo.MstKalibrasiParameter AS KP
    WHERE KP.KalibrasiID = K.KalibrasiID
) AS P
WHERE H.TanggalSensor <= DATEADD(HOUR, 7, SYSUTCDATETIME());
GO

/* ----------------------------------------------------------------------------
   Verifikasi setelah view dibuat
   ----------------------------------------------------------------------------

   1) Nilai TMAK terbaru AWLC-PKB-001:
      SELECT TOP (20)
             LoggerCode, ParameterCode, TanggalSensor,
             RawValue, OffsetValue, NilaiKalibrasi, StatusKalibrasi, DelayDetik
      FROM dbo.vw_WadLoggerKalibrasi
      WHERE LoggerCode = 'AWLC-PKB-001'
        AND ParameterCode = 'TMAK_DISTANCE'
      ORDER BY TanggalSensor DESC;

   2) Nilai terbaru per logger/parameter:
      WITH Ranked AS (
          SELECT V.*,
                 ROW_NUMBER() OVER (
                     PARTITION BY V.LoggerID, V.SensorParameterID
                     ORDER BY V.TanggalSensor DESC, V.RawID DESC, V.RawDtlID DESC
                 ) AS RowNumber
          FROM dbo.vw_WadLoggerKalibrasi AS V
          WHERE V.NilaiKalibrasi IS NOT NULL
      )
      SELECT LoggerCode, ParameterCode, TanggalSensor, RawValue, NilaiKalibrasi, DelayDetik
      FROM Ranked
      WHERE RowNumber = 1
      ORDER BY LoggerCode, ParameterCode;

   3) Bandingkan dengan hasil processor:
      SELECT TOP (20)
             V.LoggerCode, V.ParameterCode, V.TanggalSensor,
             V.RawValue, V.NilaiKalibrasi, R.NilaiHasil,
             V.KalibrasiID, V.VersiKalibrasi
      FROM dbo.vw_WadLoggerKalibrasi AS V
      LEFT JOIN dbo.TrnLoggerHasil AS R
             ON R.RawDtlID = V.RawDtlID
            AND R.IsCurrent = 1
      ORDER BY V.TanggalSensor DESC;
   ---------------------------------------------------------------------------- */
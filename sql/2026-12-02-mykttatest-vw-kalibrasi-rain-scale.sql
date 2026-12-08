/* ============================================================================
   MyKTTATest / SQL Server
   vw_WadLoggerKalibrasi — tambahan SCALE untuk RAIN_TIP
   ----------------------------------------------------------------------------
   Perubahan: parameter RAIN_TIP (curah hujan dalam tip/pulsa) kini menerima
   SCALE dan OFFSET bulanan selain TIP_FACTOR:
     RAIN_TIP : RawValue * COALESCE(TIP_FACTOR, 1) * COALESCE(SCALE, 1)
                + COALESCE(OFFSET, 0)
   Contoh: TIP_FACTOR 0.2794 (mm per tip) dan SCALE 0.7 (koreksi bulan itu)
   menghasilkan 0.19558 mm per tip untuk periode tersebut.

   Parameter lain tidak berubah:
     lainnya  : RawValue * COALESCE(SCALE, 1) + COALESCE(OFFSET, 0)
   TMAK dengan SCALE = -1 tetap berarti OFFSET - RAW.

   Pemilihan kalibrasi mengikuti processor:
     - BerlakuMulai <= TanggalSensor
     - BerlakuSampai IS NULL OR BerlakuSampai >= TanggalSensor
     - urut BerlakuMulai DESC, Versi DESC
     - Aktif sengaja tidak difilter agar identik dengan processor.
   Filter waktu: hanya TanggalSensor <= sekarang WIB (UTC+7).

   CATATAN: jalankan sebagai DBA. Script ini hanya membuat ulang view; tidak
   mengubah tabel. Rumus ini juga dipakai LegacyLoggerDataStore saat menulis
   TrnLoggerHasil, jadi hasil processor dan view tetap sama.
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
                     * COALESCE(P.ScaleValue, 1)
                     + COALESCE(P.OffsetValue, 0)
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
   SELECT TOP (20)
          LoggerCode, ParameterCode, TanggalSensor,
          RawValue, TipFactor, ScaleValue, OffsetValue,
          NilaiKalibrasi, StatusKalibrasi
   FROM dbo.vw_WadLoggerKalibrasi
   WHERE ParameterCode = 'RAIN_TIP'
   ORDER BY TanggalSensor DESC;
   ---------------------------------------------------------------------------- */

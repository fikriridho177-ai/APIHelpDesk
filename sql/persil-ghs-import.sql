-- Import persil GHS
-- Generated: 2026-12-12 02:01:27 UTC
-- Total features: 367
-- Sumber file: GHS
-- Mode: no-PostGIS (jsonb only)

BEGIN;

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '14-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.23982795324528, 0.23945592123621104, 103.2493939948511, 0.24664340960572684,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2455363915041,0.24025212810581195],[103.24566663062596,0.24027219548522055],[103.24661643349589,0.2403934297639823],[103.24666674597785,0.24045040728752348],[103.24842693425191,0.24256405818444324],[103.2493939948511,0.24370855373941297],[103.24601655415977,0.24664340960572684],[103.24347604794026,0.2436859512810506],[103.24010055987796,0.2397720128831332],[103.23982795324528,0.23945592123621104],[103.24109479645368,0.23956776259808238],[103.2455363915041,0.24025212810581195]]]]},"properties":{"Id":0,"Persil":"14-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '19-14', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21006236069705, 0.23802576312070764, 103.21428081874684, 0.24020261882555,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.21372969127054,0.23852886516284938],[103.2117997021238,0.24020261882555],[103.2104407776637,0.23858460545564464],[103.21006236069705,0.23810281548898093],[103.21137674670251,0.238060159215322],[103.21354156688132,0.23802576312070764],[103.21428081874684,0.238046225703801],[103.21372969127054,0.23852886516284938]]]]},"properties":{"Id":0,"Persil":"19-14","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-13', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.22090523121342, 0.2380123760868772, 103.22730600810276, 0.2412534243309105,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22711855751375,0.23822228937731946],[103.22367233874543,0.2412534243309105],[103.2234416361197,0.24098478807839735],[103.22131097868815,0.23847892306895538],[103.22090523121342,0.2380123760868772],[103.2212771704375,0.23802271298424843],[103.22248041504932,0.23805615336587618],[103.22381419488119,0.2380561803212265],[103.22543859836951,0.2380562129746193],[103.22730600810276,0.23808039606047735],[103.22711855751375,0.23822228937731946]]]]},"properties":{"Id":0,"Persil":"17-13","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '15-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.23353137514377, 0.2386805903547126, 103.24010055987796, 0.24266701369855598,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.23982795324528,0.23945592123621104],[103.24010055987796,0.2397720128831332],[103.2367633230171,0.24266701369855598],[103.23634899845243,0.2421823140881842],[103.23353137514377,0.2386805903547126],[103.23665465098637,0.2391757705133724],[103.23975669983656,0.2394496307340867],[103.23982795324528,0.23945592123621104]]]]},"properties":{"Id":0,"Persil":"15-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '20-14', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20366916946216, 0.23810281548898093, 103.2117997021238, 0.24337329987059667,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2117997021238,0.24020261882555],[103.20814360856711,0.24337329987059667],[103.20768235412436,0.24283427118480125],[103.20731593427982,0.24229170172232448],[103.2039939575635,0.23859837663984565],[103.20366916946216,0.2382356686880132],[103.2059042033692,0.23823776072854935],[103.21006236069705,0.23810281548898093],[103.2104407776637,0.23858460545564464],[103.2117997021238,0.24020261882555]]]]},"properties":{"Id":0,"Persil":"20-14","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '13-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.24661643349589, 0.2403934297639823, 103.25219984032786, 0.24370855373941297,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25207886084317,0.2413755084052186],[103.2493939948511,0.24370855373941297],[103.24842693425191,0.24256405818444324],[103.24666674597785,0.24045040728752348],[103.24661643349589,0.2403934297639823],[103.24691042164805,0.24043095485638796],[103.24946280071721,0.24079260495936514],[103.24978879398623,0.24083571112913946],[103.25219984032786,0.2412683834444597],[103.25207886084317,0.2413755084052186]]]]},"properties":{"Id":0,"Persil":"13-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '18-13', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21542969453735, 0.23795528961215148, 103.22367233874543, 0.24402301029305204,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22367233874543,0.2412534243309105],[103.22052347330677,0.24402301029305204],[103.2189113718035,0.2421463356071212],[103.21582481380334,0.23853028838878218],[103.21542969453735,0.238068219509052],[103.21885116838304,0.23795528961215148],[103.22036789427544,0.23799744245881363],[103.22090523121342,0.2380123760868772],[103.22131097868815,0.23847892306895538],[103.2234416361197,0.24098478807839735],[103.22367233874543,0.2412534243309105]]]]},"properties":{"Id":0,"Persil":"18-13","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '16-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.22711855751375, 0.23808039606047735, 103.2367633230171, 0.24559458558791872,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.23353137514377,0.2386805903547126],[103.23634899845243,0.2421823140881842],[103.2367633230171,0.24266701369855598],[103.2333885264676,0.24559458558791872],[103.23026155385236,0.2418368527177912],[103.22711855751375,0.23822228937731946],[103.22730600810276,0.23808039606047735],[103.22751910355065,0.23808315564671664],[103.22838676294076,0.2381585285706008],[103.22955345915517,0.23825987856864414],[103.23248285298205,0.23851435230171597],[103.23353137514377,0.2386805903547126]]]]},"properties":{"Id":0,"Persil":"16-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '19-13', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2117997021238, 0.238046225703801, 103.22052347330677, 0.24681472150308517,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22052347330677,0.24402301029305204],[103.2173494408593,0.24681472150308517],[103.21514566794407,0.2441822456635377],[103.21390188642283,0.24270560464300422],[103.2117997021238,0.24020261882555],[103.21372969127054,0.23852886516284938],[103.21428081874684,0.238046225703801],[103.2152680898628,0.23807355344103823],[103.21542969453735,0.238068219509052],[103.21582481380334,0.23853028838878218],[103.2189113718035,0.2421463356071212],[103.22052347330677,0.24402301029305204]]]]},"properties":{"Id":0,"Persil":"19-13","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '21-14', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19834135789449, 0.23823484882766988, 103.20814360856711, 0.2468428109930203,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20033482715273,0.2385824751150471],[103.2005440702506,0.23838675291066352],[103.20279337637712,0.23823484882766988],[103.20366916946216,0.2382356686880132],[103.2039939575635,0.23859837663984565],[103.20731593427982,0.24229170172232448],[103.20768235412436,0.24283427118480125],[103.20814360856711,0.24337329987059667],[103.20414291785069,0.2468428109930203],[103.19834135789449,0.24044064943787827],[103.19866248455946,0.24014675225993312],[103.20033482715273,0.2385824751150471]]]]},"properties":{"Id":0,"Persil":"21-14","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2236723387454, 0.23822228937731096, 103.2333885264676, 0.24856716752896726,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2333885264676,0.24559458558789893],[103.22996183046023,0.24856716752896726],[103.22892414327923,0.24736878209461613],[103.2236723387454,0.24125342433088723],[103.22711855751375,0.23822228937731096],[103.23026155385234,0.24183685271778987],[103.2333885264676,0.24559458558789893]]]]},"properties":{"Id":0,"Persil":"17-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '22-14', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1959010911637, 0.24044064943787827, 103.20414291785069, 0.2491732732225126,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19834135789449,0.24044064943787827],[103.20414291785069,0.2468428109930203],[103.20145565299197,0.2491732732225126],[103.1959010911637,0.24266758675026895],[103.19605822872322,0.2425301805253918],[103.19834135789449,0.24044064943787827]]]]},"properties":{"Id":0,"Persil":"22-14","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '15-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.23676332301709, 0.2397720128831199, 103.24601655415975, 0.24955914011889596,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.24601655415975,0.24664340960573136],[103.24266110990999,0.24955914011889596],[103.24103184670703,0.2476588261331201],[103.23832368390116,0.24449241134228408],[103.23676332301709,0.24266701369854207],[103.24010055987796,0.2397720128831199],[103.24347604794025,0.2436859512810567],[103.24601655415975,0.24664340960573136]]]]},"properties":{"Id":0,"Persil":"15-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '20-13', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20814360856711, 0.24020261882553065, 103.2173494408593, 0.24996178979778536,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2173494408593,0.24681472150306433],[103.21377137133972,0.24996178979778536],[103.21263944055622,0.24864234129300236],[103.20990449796447,0.24543110337078664],[103.20814360856711,0.24337329987058023],[103.21179970212378,0.24020261882553065],[103.21390188642283,0.24270560464299604],[103.21514566794407,0.24418224566354496],[103.2173494408593,0.24681472150306433]]]]},"properties":{"Id":0,"Persil":"20-13","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '12-08', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.26467938198113, 0.2519481128274619, 103.27196355317973, 0.2594633261527487,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.27196355317973,0.2568664258383706],[103.27179037037291,0.2570203490372789],[103.2690417115497,0.2594633261527487],[103.26467938198113,0.2545203691575318],[103.26761815033389,0.2519481128274619],[103.27196355317973,0.2568664258383706]]]]},"properties":{"Id":0,"Persil":"12-08","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '12-09', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25880511017013, 0.24529640702609568, 103.26761815033389, 0.2545203691575318,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.26174124024763,0.24529640702609568],[103.26761815033389,0.2519481128274619],[103.26467938198113,0.2545203691575318],[103.25892472161655,0.2479137710350109],[103.25880511017013,0.24777645233656675],[103.26174124024763,0.24529640702609568]]]]},"properties":{"Id":0,"Persil":"12-09","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '02-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.32212472997486, 0.2503411173475494, 103.3312333865871, 0.2596552524896175,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.3257761397815,0.2503411173475494],[103.32989560989932,0.25523251979044975],[103.3308223998323,0.2563524480264736],[103.3312333865871,0.25676449567602694],[103.32997670053118,0.2578922275880351],[103.32864319567427,0.25900467892827483],[103.32791096212293,0.2596552524896175],[103.32766391799996,0.25934292232866457],[103.32671402666271,0.2582426296638391],[103.32212472997486,0.25343269247688305],[103.3257761397815,0.2503411173475494]]]]},"properties":{"Id":0,"Persil":"02-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '18-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.22052347330676, 0.24125342433088723, 103.22996183046023, 0.25133468360331573,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22996183046023,0.24856716752896726],[103.22677151542409,0.25133468360331573],[103.22259622553509,0.2464359409082472],[103.22052347330676,0.24402301029303441],[103.2236723387454,0.24125342433088723],[103.22892414327923,0.24736878209461613],[103.22996183046023,0.24856716752896726]]]]},"properties":{"Id":0,"Persil":"18-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '16-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2333885264676, 0.24266701369854207, 103.24266110990999, 0.252487400731074,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.24266110990999,0.24955914011889596],[103.23929123276774,0.252487400731074],[103.23610864303515,0.2487811087295049],[103.23427124079983,0.2466553597616207],[103.2333885264676,0.24559458558789893],[103.23676332301709,0.24266701369854207],[103.23832368390116,0.24449241134228408],[103.24103184670703,0.2476588261331201],[103.24266110990999,0.24955914011889596]]]]},"properties":{"Id":0,"Persil":"16-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '21-13', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20414291785067, 0.24337329987058023, 103.21377137133972, 0.2533068037901822,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.21377137133972,0.24996178979778536],[103.2099682301417,0.2533068037901822],[103.20984228369639,0.25316744212984027],[103.2087105203969,0.25190523068308973],[103.20826283620981,0.25141085867463403],[103.20820523733792,0.2513380201397884],[103.207688581205,0.2507785483642129],[103.20589962906384,0.24878634957970658],[103.20523799456033,0.24805153428359417],[103.20469878548377,0.2474563039061639],[103.20423518052982,0.24694462538248216],[103.20414291785067,0.2468428109930219],[103.20814360856711,0.24337329987058023],[103.20990449796447,0.24543110337078664],[103.21263944055622,0.24864234129300236],[103.21377137133972,0.24996178979778536]]]]},"properties":{"Id":0,"Persil":"21-13","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '14-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.24601655415975, 0.24370855373939954, 103.25534560017005, 0.25363643528473584,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2536225926285,0.2522548911936349],[103.25205381317636,0.25363643528473584],[103.24997519150475,0.25125176030908575],[103.24601655415975,0.24664340960573136],[103.24939399485112,0.24370855373939954],[103.25096243497606,0.24556477155811848],[103.25534560017005,0.25075149492908233],[103.2536225926285,0.2522548911936349]]]]},"properties":{"Id":0,"Persil":"14-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '19-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2173494408593, 0.24402301029303441, 103.22677151542409, 0.2541519342277878,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22677151542409,0.25133468360331573],[103.22352385555831,0.2541519342277878],[103.22100011437146,0.25117094729968154],[103.21794011897335,0.2475203060880279],[103.2173494408593,0.24681472150306433],[103.22052347330676,0.24402301029303441],[103.22259622553509,0.2464359409082472],[103.22677151542409,0.25133468360331573]]]]},"properties":{"Id":0,"Persil":"19-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '23-14', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19249062181783, 0.24266758675026895, 103.20145565299197, 0.2522011827758429,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1959010911637,0.24266758675026895],[103.20145565299197,0.2491732732225126],[103.19796414622377,0.2522011827758429],[103.19249062181783,0.2456461428027892],[103.19267774341002,0.2454861818636957],[103.1959010911637,0.24266758675026895]]]]},"properties":{"Id":0,"Persil":"23-14","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.22996183046023, 0.24559458558789893, 103.23929123276774, 0.25543023559660283,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.23929123276774,0.252487400731074],[103.23590457006235,0.25543023559660283],[103.22996183046023,0.24856716752896726],[103.2333885264676,0.24559458558789893],[103.23427124079983,0.2466553597616207],[103.23610864303515,0.2487811087295049],[103.23929123276774,0.252487400731074]]]]},"properties":{"Id":0,"Persil":"17-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '22-13', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20145565299195, 0.2468428109930219, 103.2099682301417, 0.2558167170445797,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2099682301417,0.2533068037901822],[103.20711455227651,0.2558167170445797],[103.2049086940669,0.25322932753973126],[103.20228575161018,0.25014551545368024],[103.20145565299195,0.24917327322251004],[103.20414291785067,0.2468428109930219],[103.20423518052982,0.24694462538248216],[103.20469878548377,0.2474563039061639],[103.20523799456033,0.24805153428359417],[103.20589962906384,0.24878634957970658],[103.207688581205,0.2507785483642129],[103.20820523733792,0.2513380201397884],[103.20826283620981,0.25141085867463403],[103.2087105203969,0.25190523068308973],[103.20984228369639,0.25316744212984027],[103.2099682301417,0.2533068037901822]]]]},"properties":{"Id":0,"Persil":"22-13","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '15-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.24266110990999, 0.24664340960573136, 103.25205381317636, 0.25653773519088496,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25205381317636,0.25363643528473584],[103.24865585095843,0.25653773519088496],[103.24682079626206,0.2543953518645739],[103.2456777076488,0.25306478609968314],[103.24360024575422,0.25065451581540654],[103.24266110990999,0.24955914011889596],[103.24601655415975,0.24664340960573136],[103.24997519150475,0.25125176030908575],[103.25205381317636,0.25363643528473584]]]]},"properties":{"Id":0,"Persil":"15-10","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '20-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21377137133972, 0.24681472150306433, 103.22352385555831, 0.25721345281585406,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22352385555831,0.2541519342277878],[103.2199945953181,0.25721345281585406],[103.21844794551502,0.2554088388095159],[103.21689448291298,0.25359861555054514],[103.21408488352093,0.25032723925407785],[103.21377137133972,0.24996178979778536],[103.2173494408593,0.24681472150306433],[103.21794011897335,0.2475203060880279],[103.22100011437146,0.25117094729968154],[103.22352385555831,0.2541519342277878]]]]},"properties":{"Id":0,"Persil":"20-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '13-09', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25534560017005, 0.24787132515755214, 103.26467938198113, 0.25753480094594977,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.26467938198113,0.2545203691575318],[103.26123542134417,0.25753480094594977],[103.25983196010745,0.2558648888890875],[103.25534560017005,0.25075149492909893],[103.25536359919286,0.25073579001176854],[103.25869278987477,0.24787132515755214],[103.25892472161655,0.2479137710350109],[103.26467938198113,0.2545203691575318]]]]},"properties":{"Id":0,"Persil":"13-09","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '25-14', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18553661470021, 0.24860880100763671, 103.19457384107665, 0.25807624948340085,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18902967092289,0.24860880100763671],[103.19457384107665,0.2551413161143239],[103.19118951843328,0.25807624948340085],[103.18887241698111,0.2553960847643243],[103.18553661470021,0.2516441839637954],[103.1858443249874,0.25138760907518065],[103.1883178604096,0.24922976554805645],[103.18902967092289,0.24860880100763671]]]]},"properties":{"Id":0,"Persil":"25-14","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '18-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.22677151542409, 0.24856716752896726, 103.23590457006235, 0.25824699883637475,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.23590457006235,0.25543023559660283],[103.23266298008292,0.25824699883637475],[103.22677151542409,0.25133468360331573],[103.22996183046023,0.24856716752896726],[103.23590457006235,0.25543023559660283]]]]},"properties":{"Id":0,"Persil":"18-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '23-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19796414622377, 0.24917327322251004, 103.20711455227651, 0.25883366698114024,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20711455227651,0.2558167170445797],[103.20368437969317,0.25883366698114024],[103.19990033531536,0.2544514196469876],[103.19796414622377,0.25220118277583153],[103.20145565299195,0.24917327322251004],[103.20228575161018,0.25014551545368024],[103.2049086940669,0.25322932753973126],[103.20711455227651,0.2558167170445797]]]]},"properties":{"Id":0,"Persil":"23-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '16-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.23929123276774, 0.24955914011889596, 103.24865585095843, 0.259473257763596,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.24865585095843,0.25653773519088496],[103.24529579802402,0.259473257763596],[103.2447242744494,0.2587886633438216],[103.24269756116455,0.25645426137749583],[103.23929123276774,0.252487400731074],[103.24266110990999,0.24955914011889596],[103.24360024575422,0.25065451581540654],[103.2456777076488,0.25306478609968314],[103.24682079626206,0.2543953518645739],[103.24865585095843,0.25653773519088496]]]]},"properties":{"Id":0,"Persil":"16-10","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '21-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2099682301417, 0.24996178979778536, 103.2199945953181, 0.2603729196680543,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2199945953181,0.25721345281585406],[103.21635240678957,0.2603729196680543],[103.21595591110467,0.2599322835824315],[103.2099682301417,0.2533068037901822],[103.21377137133972,0.24996178979778536],[103.21408488352093,0.25032723925407785],[103.21689448291298,0.25359861555054514],[103.21844794551502,0.2554088388095159],[103.2199945953181,0.25721345281585406]]]]},"properties":{"Id":0,"Persil":"21-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '14-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25205381317636, 0.25075149492908233, 103.26123542134415, 0.26043327344166,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.26123542134415,0.2575348009459261],[103.25792393010694,0.26043327344166],[103.25440618009868,0.2563621379196704],[103.25205381317636,0.25363643528473584],[103.2536225926285,0.2522548911936349],[103.25534560017005,0.25075149492908233],[103.25983196010745,0.255864888889078],[103.26123542134415,0.2575348009459261]]]]},"properties":{"Id":0,"Persil":"14-09","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '26-14', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1822084987144, 0.2516441839637954, 103.19118951843328, 0.26097835786887297,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18553661470021,0.2516441839637954],[103.18887241698111,0.2553960847643243],[103.19118951843328,0.25807624948340085],[103.18784303339199,0.26097835786887297],[103.18713559381287,0.2601835862368511],[103.18625987609272,0.25913943965840075],[103.1822084987144,0.25442712344895446],[103.18236862562314,0.2542857102267709],[103.18553661470021,0.2516441839637954]]]]},"properties":{"Id":0,"Persil":"26-14","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '19-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.22352385555831, 0.25133468360331573, 103.23266298008292, 0.26108674507049,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.23266298008292,0.25824699883637475],[103.22939492830005,0.26108674507049],[103.22352385555831,0.2541519342277878],[103.22677151542409,0.25133468360331573],[103.23266298008292,0.25824699883637475]]]]},"properties":{"Id":0,"Persil":"19-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '24-13', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19457384107665, 0.25220118277583153, 103.20368437969317, 0.2618436555618894,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20368437969317,0.25883366698114024],[103.2002621078571,0.2618436555618894],[103.19457384107665,0.25514131611432206],[103.19796414622375,0.25220118277583153],[103.19990033531535,0.25445141964698753],[103.20368437969317,0.25883366698114024]]]]},"properties":{"Id":0,"Persil":"24-13","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '03-05', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.31237352882994, 0.2462007477567959, 103.32212472997486, 0.2561127323264464,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.31533211742385,0.24631354410010675],[103.32212472997486,0.25343269247688305],[103.31895936600222,0.2561127323264464],[103.31893210639474,0.2560806940537024],[103.31799105978463,0.2549823046596305],[103.31707353091589,0.2539765181211255],[103.31521044121195,0.2518610995272833],[103.31237352882994,0.24852266157297456],[103.31501367945216,0.2462007477567959],[103.31533211742385,0.24631354410010675]]]]},"properties":{"Id":0,"Persil":"03-05","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.23590457006235, 0.252487400731074, 103.24529579802402, 0.26241849202401013,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.24266235815665,0.2617922601842807],[103.24195594225753,0.26241849202401013],[103.24047790651207,0.2607118544206729],[103.23590457006235,0.25543023559660283],[103.23929123276774,0.252487400731074],[103.24269756116455,0.25645426137749583],[103.2447242744494,0.2587886633438216],[103.24529579802402,0.259473257763596],[103.24500126413545,0.25974448822827134],[103.24266235815665,0.2617922601842807]]]]},"properties":{"Id":0,"Persil":"17-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '01-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.3257761397815, 0.24977728070809813, 103.33448811589008, 0.25676449567602694,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.32643872328111,0.24977728070809813],[103.33377221468207,0.2534051160539578],[103.33448811589008,0.2536997265622726],[103.3312333865871,0.25676449567602694],[103.3308223998323,0.2563524480264736],[103.32989560989932,0.25523251979044975],[103.3257761397815,0.2503411173475494],[103.32643872328111,0.24977728070809813]]]]},"properties":{"Id":0,"Persil":"01-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '22-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20711455227651, 0.2533068037901822, 103.21635240678957, 0.26303043455753755,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.21635240678957,0.2603729196680543],[103.21328884920105,0.26303043455753755],[103.21296140677478,0.26264852176827974],[103.20936785606635,0.25845976461228726],[103.20711455227651,0.2558167170445797],[103.2099682301417,0.2533068037901822],[103.21595591110467,0.2599322835824315],[103.21635240678957,0.2603729196680543]]]]},"properties":{"Id":0,"Persil":"22-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '15-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.24979775666625, 0.25487355633102554, 103.25792393010695, 0.26341196012539847,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25312148815145,0.25487355633102554],[103.25440618009868,0.2563621379196705],[103.25792393010695,0.2604332734416705],[103.25452078117817,0.26341196012539847],[103.25410892194371,0.26293150212972943],[103.25209562469453,0.26055870516999974],[103.24979775666625,0.25788182028884826],[103.25312148815145,0.25487355633102554]]]]},"properties":{"Id":0,"Persil":"15-09","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '20-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2199945953181, 0.2541519342277878, 103.22939492830005, 0.26411590479888114,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22939492830005,0.26108674507049],[103.22590888079931,0.26411590479888114],[103.22081348537165,0.2581689259006482],[103.2199945953181,0.25721345281585406],[103.22352385555831,0.2541519342277878],[103.22939492830005,0.26108674507049]]]]},"properties":{"Id":0,"Persil":"20-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '27-14', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17836668524167, 0.25442712344895446, 103.18784303339199, 0.2642502512257052,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1822084987144,0.25442712344895446],[103.18625987609272,0.25913943965840075],[103.18713559381287,0.2601835862368511],[103.18784303339199,0.26097835786887297],[103.18407012505449,0.2642502512257052],[103.18349411178862,0.26360757023961656],[103.18160564138792,0.26147624022750765],[103.18060847432844,0.2603680214478265],[103.17924914024478,0.25883304698486187],[103.17836668524167,0.25781538344545146],[103.17858376716977,0.2576282330780058],[103.1822084987144,0.25442712344895446]]]]},"properties":{"Id":0,"Persil":"27-14","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', 'Raw', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.31692527453265, 0.2622175110180415, 103.33759599852759, 0.28140343311318483,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.31818940664022,0.28045798941466393],[103.31740385051597,0.28140343311318483],[103.31692527453265,0.2808660105817688],[103.3177257846726,0.2793774444002123],[103.3182583087175,0.2784395691819378],[103.31884787427266,0.27750170158598253],[103.31936890375414,0.27681893912593947],[103.32018140937579,0.2762209804625729],[103.32050230300115,0.275987734233701],[103.3207043600928,0.27574848919454026],[103.3209182942065,0.27555710054626087],[103.32110845414101,0.27541356324379856],[103.32153037631518,0.27506069412448786],[103.32172053792888,0.27490519302383043],[103.32198200535115,0.27472577458173336],[103.32212462865175,0.27459419408102625],[103.32220782988465,0.274486532560917],[103.32251089210085,0.2742951561783689],[103.32258814812337,0.2742114211824844],[103.32273206938953,0.27407510514705263],[103.32285260314694,0.27391236595247015],[103.3229774141108,0.273685073194522],[103.32317947192226,0.273439845716284],[103.32329238913601,0.2732843334409908],[103.32341126313774,0.2730211486374482],[103.32350042855336,0.27275197778038385],[103.32358961790864,0.27230933316129374],[103.32363500980783,0.2720517210380815],[103.32364454388289,0.27185551758451987],[103.32367309457999,0.2716401748547716],[103.32367311831615,0.2714678974811576],[103.32366838458401,0.27132433233994097],[103.32371119835689,0.27108984965669264],[103.32382055059055,0.27093194395865383],[103.32396317863808,0.2707644719075241],[103.32406777538152,0.27062092195782106],[103.32407729814702,0.27050607167403745],[103.32407731652826,0.27037207813320646],[103.32405831827108,0.270257223884857],[103.32399653521824,0.270166291114149],[103.32393525285202,0.27003498090268924],[103.32385802730676,0.2698973875399043],[103.32375111038603,0.2696281892894777],[103.32372142309693,0.2694666751281689],[103.32372144108444,0.2693350743530179],[103.32373929775827,0.2691077663896292],[103.32375120763392,0.26891634872158576],[103.32384035778921,0.26875485099319585],[103.32389929671919,0.268715029959205],[103.32388149310376,0.2685535174405275],[103.32392892743493,0.26844923734132436],[103.3239913240506,0.2683984001910735],[103.32411910449805,0.2681770891965529],[103.32417418732899,0.26801937521532176],[103.3242573906657,0.26789376771974965],[103.32426929919909,0.26771132277507137],[103.3243049735961,0.2675408448070636],[103.32434657565624,0.26747505011806416],[103.32435322931899,0.26730892294207587],[103.32436465406626,0.2671883303044073],[103.32437036967856,0.2671041065632494],[103.32440453692388,0.26706410460350644],[103.32435130225133,0.2670305989051205],[103.32435701202544,0.2669894445229224],[103.32437413473541,0.26691479331532514],[103.32442452780343,0.2668707737709069],[103.32440932359496,0.2668190884523459],[103.32439713285352,0.2667458369642621],[103.32433219935238,0.2665165236028732],[103.32429180672509,0.26642679023953314],[103.32427636803227,0.2663514167488525],[103.32426332111021,0.2661647810794695],[103.32427286368836,0.2660185698909449],[103.32427478187181,0.26589414756374047],[103.32428809941575,0.2658367235730007],[103.32433183768208,0.2657917459968368],[103.32445543165953,0.26576974965245964],[103.32450841676292,0.26574469291357744],[103.32460230807506,0.2656729234619303],[103.3246546035149,0.2656214866368416],[103.3247294780846,0.2655700528903221],[103.32480792084128,0.2654958885699353],[103.32491250849954,0.2654169423231217],[103.32507982752384,0.2652717695022502],[103.32518251416931,0.2651899516791036],[103.32525667825834,0.2651196151297611],[103.32537091771863,0.26502437557182607],[103.32544080114815,0.26497270182525245],[103.32548857950528,0.26493059604095237],[103.32557700644671,0.2648427943800785],[103.32569128433221,0.2647268814855651],[103.32600623802495,0.26447269522858446],[103.32610512098458,0.2643462816092345],[103.32615414877188,0.26440231977735335],[103.32619493866824,0.2644477148906016],[103.32645926590888,0.2642205464889837],[103.32655137507273,0.26414578570406166],[103.32669398983076,0.26407402268872493],[103.32678792652518,0.26401849980517345],[103.326894890479,0.26394314282158265],[103.32710524079576,0.2638857454206041],[103.32739248811636,0.26376088297736805],[103.32759451416857,0.2637459556523729],[103.32763907510679,0.2637698891441103],[103.32768958032653,0.2637758778438915],[103.32781436869038,0.2637100942011813],[103.32798371321694,0.2637041352406766],[103.32818870947327,0.2636951901644948],[103.3283907228348,0.26377597269856734],[103.32852143516617,0.26384478186341404],[103.3286611176782,0.26386828561855175],[103.32874128061233,0.2638777118821468],[103.32901837681521,0.2638316889671482],[103.32918475608929,0.2637838565035045],[103.32940817496375,0.26375517372610746],[103.32959178215957,0.26373426199132677],[103.32962743063068,0.263755801546932],[103.32965833037575,0.2637414492305287],[103.32970157446286,0.2637266200319388],[103.32980425493008,0.26369217832207437],[103.3298812649006,0.2636692183355251],[103.32994285063677,0.2636842125309231],[103.32998679576146,0.2636476978482811],[103.33005952623692,0.2636347868254401],[103.33012512013151,0.2636692512736091],[103.33018929639182,0.26364054694874905],[103.33025774354724,0.26366639788601215],[103.33031193743204,0.26363769221045763],[103.33041318651813,0.2636434484809677],[103.3306099802972,0.2636563959010949],[103.33066702075374,0.263669324452151],[103.33080761069454,0.2636338110941225],[103.33098587509068,0.2635770073357495],[103.33112393877528,0.2635487815400799],[103.33140912681581,0.2637210980770037],[103.33149089599215,0.2637759936066682],[103.33155903249325,0.2637095433779609],[103.33164936174386,0.263616238273658],[103.33172780019423,0.2635755720842395],[103.33182524348275,0.26360429824405285],[103.33189891313495,0.2636784834768108],[103.33195356807848,0.2637574516516453],[103.33199395927923,0.2638603454209231],[103.33204624447386,0.263886672747957],[103.33216982989777,0.26393215171780343],[103.33226964964756,0.26396327097121247],[103.33233381928446,0.26398481440444327],[103.33245404702852,0.2639599061384952],[103.33269767646213,0.26387320175539025],[103.33276898682814,0.26381638350650205],[103.33286704052225,0.26372367757048987],[103.33295023031238,0.2636997612623104],[103.33300370900994,0.2636878047096523],[103.33309879215435,0.2635921074126363],[103.3331611833087,0.2635831429979377],[103.33324735240892,0.26349641731024614],[103.33334757176577,0.26350181450631127],[103.33361136979224,0.2636705391677002],[103.33379318820091,0.26369927671749455],[103.33391084552188,0.26364186648054766],[103.33408910549633,0.2636203557110164],[103.3342067604459,0.26358089111468763],[103.33430301834453,0.26358808234221937],[103.33447772608261,0.26346966451719733],[103.33468807048766,0.26346251456482456],[103.33477364536844,0.2633763869023382],[103.33485921596146,0.26332256142481875],[103.33495286821548,0.26326371224281886],[103.33499565882968,0.2631967208493039],[103.33505270747986,0.263148873411535],[103.33505271636302,0.2630818762635012],[103.33513353390725,0.26302446099187266],[103.33520959412198,0.26299575814236326],[103.33530943401333,0.2628761337689921],[103.3354282759663,0.262847436652023],[103.33551385147696,0.2627565234131475],[103.3356182025292,0.26267231240055733],[103.33565742672134,0.26261489151510586],[103.33574299779806,0.2625574768396924],[103.33579292074572,0.2624749334411362],[103.33596477436507,0.26237194830227645],[103.33604581229442,0.2622175110180415],[103.33712158610628,0.2634129628150574],[103.33733380891677,0.2635814414998771],[103.3373337911388,0.26371543595183083],[103.33739637466302,0.26375037863887113],[103.3374771808853,0.26377910260775805],[103.33755560685114,0.2638341466004574],[103.33759599852759,0.2639346478890409],[103.33758884788733,0.2640877834656549],[103.33758861066943,0.2640906446094926],[103.33611161005517,0.2636329023814994],[103.33331419538047,0.26398026447348333],[103.33274160598812,0.26400571299436665],[103.33179631670437,0.26416874303329463],[103.33005790095856,0.264384605944223],[103.32724895397803,0.2659975340274752],[103.32520418855458,0.270023495838644],[103.32317316198956,0.27402238317293615],[103.32298885298765,0.27422271899408396],[103.32304360379862,0.2742774700655803],[103.32301777613597,0.2743283221022493],[103.31990322359646,0.2773979195916272],[103.31776385738068,0.27947929215477],[103.31818940664022,0.28045798941466393]]]]},"properties":{"Id":0,"Persil":"Raw","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '03-03', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.32457156635876, 0.2596552524896175, 103.33112393877528, 0.2644477148906016,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.32739248811636,0.26376088297736805],[103.32710524079576,0.2638857454206041],[103.326894890479,0.26394314282158265],[103.32678792652518,0.26401849980517345],[103.32669398983076,0.26407402268872493],[103.32655137507273,0.26414578570406166],[103.32645926590888,0.2642205464889837],[103.32619493866824,0.2644477148906016],[103.32615414877188,0.26440231977735335],[103.32610512098458,0.2643462816092345],[103.32542311233328,0.2635667542293154],[103.32486191825002,0.2629290010099419],[103.32457156635876,0.26259487855748803],[103.32468812954995,0.26249224993125403],[103.32600806335319,0.26131150745628134],[103.32754124377134,0.2599837389851228],[103.32791096212293,0.2596552524896175],[103.32821882526834,0.2600444743533265],[103.32883905773421,0.26075494008370104],[103.32962920716503,0.2616762539286682],[103.33004746983765,0.2620268477618879],[103.33036114653207,0.262443228290836],[103.33064632118467,0.26271604011251465],[103.33098851228026,0.26318267246316485],[103.33112393877528,0.2635487815400799],[103.33098587509068,0.2635770073357495],[103.33080761069454,0.2636338110941225],[103.33066702075374,0.263669324452151],[103.3306099802972,0.2636563959010949],[103.33041318651813,0.2636434484809677],[103.33031193743204,0.26363769221045763],[103.33025774354724,0.26366639788601215],[103.33018929639182,0.26364054694874905],[103.33012512013151,0.2636692512736091],[103.33005952623692,0.2636347868254401],[103.32998679576146,0.2636476978482811],[103.32994285063677,0.2636842125309231],[103.3298812649006,0.2636692183355251],[103.32980425493008,0.26369217832207437],[103.32970157446286,0.2637266200319388],[103.32965833037575,0.2637414492305287],[103.32962743063068,0.263755801546932],[103.32959178215957,0.26373426199132677],[103.32940817496375,0.26375517372610746],[103.32918475608929,0.2637838565035045],[103.32901837681521,0.2638316889671482],[103.32874128061233,0.2638777118821468],[103.3286611176782,0.26386828561855175],[103.32852143516617,0.26384478186341404],[103.3283907228348,0.26377597269856734],[103.32818870947327,0.2636951901644948],[103.32798371321694,0.2637041352406766],[103.32781436869038,0.2637100942011813],[103.32768958032653,0.2637758778438915],[103.32763907510679,0.2637698891441103],[103.32759451416857,0.2637459556523729],[103.32739248811636,0.26376088297736805]]]]},"properties":{"Id":0,"Persil":"03-03","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '25-13', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19118951843326, 0.25514131611432206, 103.2002621078571, 0.2647743515965454,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2002621078571,0.2618436555618894],[103.196929975834,0.2647743515965454],[103.19412102452138,0.261487349568281],[103.1913109040309,0.2582166549919538],[103.19118951843326,0.25807624948340097],[103.19457384107665,0.25514131611432206],[103.2002621078571,0.2618436555618894]]]]},"properties":{"Id":0,"Persil":"25-13","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '14-08', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25792393010695, 0.25753480094594977, 103.26489772888536, 0.26543405610313264,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.26409754822556,0.2638141114254845],[103.26244185081437,0.26526901055473556],[103.26225402625845,0.26543405610313264],[103.26201328388619,0.26515607726587753],[103.25828127333797,0.26084683196802944],[103.25792393010695,0.2604332734416705],[103.26123542134417,0.25753480094594977],[103.26323517911118,0.25991422215029564],[103.26386684874745,0.2607513953937553],[103.26428579996704,0.2610982991121041],[103.26448778735816,0.2613166580803081],[103.26450262556133,0.26143330267524106],[103.2645798535303,0.2615350017881119],[103.26465114350935,0.26160978257253065],[103.26466909898903,0.26177093698643233],[103.26468868825651,0.2619467551452313],[103.26489772888536,0.2627220086582295],[103.26435578478099,0.26317175427791684],[103.26382653829312,0.26352349392077695],[103.26409754822556,0.2638141114254845]]]]},"properties":{"Id":0,"Persil":"14-08","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '18-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.23266298008294, 0.2554302355966136, 103.24195594225755, 0.2651907837561609,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.23857312402652,0.2651812719968486],[103.23266298008294,0.25824699883641405],[103.23590457006235,0.2554302355966136],[103.24047790651207,0.26071185442067296],[103.24195594225755,0.26241849202401757],[103.23878818156942,0.2651907837561609],[103.23869225022479,0.265077449631923],[103.23857312402652,0.2651812719968486]]]]},"properties":{"Id":0,"Persil":"18-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '23-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20368437969317, 0.2558167170445797, 103.21328884920105, 0.2660066087561823,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.21328884920105,0.26303043455753755],[103.20985793099415,0.2660066087561823],[103.20779725713075,0.26361427228769496],[103.20389370284532,0.25907608160985024],[103.20368437969317,0.25883366698114024],[103.20711455227651,0.2558167170445797],[103.20936785606635,0.25845976461228726],[103.21296140677478,0.26264852176827974],[103.21328884920105,0.26303043455753755]]]]},"properties":{"Id":0,"Persil":"23-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '16-09', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.24576381861698, 0.2570579365902872, 103.25452078117817, 0.2663501976745726,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.24909760129063,0.2570579365902872],[103.24971284220945,0.25778289991951425],[103.25209562469453,0.26055870516999974],[103.25410892194371,0.26293150212972943],[103.25452078117817,0.26341196012539847],[103.25116383206164,0.2663501976745726],[103.24934283372235,0.2642122923904559],[103.24763429964327,0.2621998348124317],[103.24576381861698,0.2600204175244482],[103.24909760129063,0.2570579365902872]]]]},"properties":{"Id":0,"Persil":"16-09","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '28-14', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17536998977425, 0.25781538344545146, 103.18407012505449, 0.2669345337110418,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17836668524167,0.25781538344545146],[103.17924914024478,0.25883304698486187],[103.18060847432842,0.2603680214478265],[103.18160564138789,0.26147624022750765],[103.18349411178863,0.26360757023961656],[103.18407012505449,0.2642502512257052],[103.18097479384016,0.2669345337110418],[103.17830262789138,0.2638334433491538],[103.17578053229093,0.2608868435690351],[103.17572350967747,0.26078395553697425],[103.17549301957646,0.2605327040397745],[103.17536998977425,0.26039888536731903],[103.17836668524167,0.25781538344545146]]]]},"properties":{"Id":0,"Persil":"28-14","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '21-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21635240678957, 0.25721345281585406, 103.22590888079931, 0.2671336930482332,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22590888079931,0.26411590479888114],[103.22243590563679,0.2671336930482332],[103.21635240678957,0.2603729196680543],[103.2199945953181,0.25721345281585406],[103.22081348537165,0.2581689259006482],[103.22590888079931,0.26411590479888114]]]]},"properties":{"Id":0,"Persil":"21-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '26-13', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18784303339196, 0.25807624948340097, 103.196929975834, 0.2676811488590714,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.196929975834,0.26477435159654544],[103.19362500287694,0.2676811488590714],[103.18846602459654,0.2616782566017104],[103.18784303339196,0.26097835786886375],[103.19118951843326,0.25807624948340097],[103.1913109040309,0.25821665499195373],[103.19412102452138,0.261487349568281],[103.196929975834,0.26477435159654544]]]]},"properties":{"Id":0,"Persil":"26-13","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '19-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.22939492830005, 0.25824699883641405, 103.23857312402652, 0.268045650081405,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.23857312402652,0.2651812719968486],[103.23531547689551,0.2680204119972348],[103.23528636353834,0.268045650081405],[103.22939492830005,0.26108674507049173],[103.23266298008294,0.25824699883641405],[103.23857312402652,0.2651812719968486]]]]},"properties":{"Id":0,"Persil":"19-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '15-08', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25452078117817, 0.2604332734416705, 103.26225402625845, 0.27053001154888406,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.26085271649141,0.2702903293823356],[103.26057918508235,0.27053001154888406],[103.25871040326393,0.2683041492409714],[103.25859221769262,0.26816601402496343],[103.25659118077854,0.26582720589132786],[103.25452078117817,0.26341196012539847],[103.25792393010695,0.2604332734416705],[103.25828127333797,0.26084683196802944],[103.26201328388619,0.26515607726587753],[103.26225402625845,0.26543405610313264],[103.25905816719202,0.26824232182911006],[103.26085271649141,0.2702903293823356]]]]},"properties":{"Id":0,"Persil":"15-08","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '04-03', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.32124422751227, 0.26259487855748803, 103.32610512098458, 0.2685535174405275,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.32486191825002,0.2629290010099419],[103.32542311233328,0.2635667542293154],[103.32610512098458,0.2643462816092345],[103.32600623802495,0.26447269522858446],[103.32569128433221,0.2647268814855651],[103.32557700644671,0.2648427943800785],[103.32548857950528,0.26493059604095237],[103.32544080114815,0.26497270182525245],[103.32537091771863,0.26502437557182607],[103.32525667825834,0.2651196151297611],[103.32518251416931,0.2651899516791036],[103.32507982752384,0.2652717695022502],[103.32491250849954,0.2654169423231217],[103.32480792084128,0.2654958885699353],[103.3247294780846,0.2655700528903221],[103.3246546035149,0.2656214866368416],[103.32460230807506,0.2656729234619303],[103.32450841676292,0.26574469291357744],[103.32445543165953,0.26576974965245964],[103.32433183768208,0.2657917459968368],[103.32428809941575,0.2658367235730007],[103.32427478187181,0.26589414756374047],[103.32427286368836,0.2660185698909449],[103.32426332111021,0.2661647810794695],[103.32427636803227,0.2663514167488525],[103.32429180672509,0.26642679023953314],[103.32433219935238,0.2665165236028732],[103.32439713285352,0.2667458369642621],[103.32440932359496,0.2668190884523459],[103.32442452780343,0.2668707737709069],[103.32437413473541,0.26691479331532514],[103.32435701202544,0.2669894445229224],[103.32435130225133,0.2670305989051205],[103.32440453692388,0.26706410460350644],[103.32437036967856,0.2671041065632494],[103.32436465406626,0.2671883303044073],[103.32435322931899,0.26730892294207587],[103.32434657565624,0.26747505011806416],[103.3243049735961,0.2675408448070636],[103.32426929919909,0.26771132277507137],[103.3242573906657,0.26789376771974965],[103.32417418732899,0.26801937521532176],[103.32411910449805,0.2681770891965529],[103.3239913240506,0.2683984001910735],[103.32392892743493,0.26844923734132436],[103.32388149310376,0.2685535174405275],[103.32380426339401,0.26844583340816264],[103.32375079548062,0.2683800256379264],[103.3236854487036,0.2682783251115395],[103.32357850554907,0.2682005462675342],[103.32352504333262,0.2680928655408924],[103.32340621724863,0.26800910322152266],[103.32339435952582,0.26781768230580694],[103.32332306680085,0.26774589025781703],[103.32320423746872,0.26768605537377066],[103.32307353414764,0.26755443664248696],[103.32290717797454,0.2674347767246008],[103.32282401125664,0.26729120086304675],[103.32270520304135,0.2670758379089845],[103.32255073548582,0.26692028858301864],[103.32240813222268,0.26690830529686554],[103.32231307203301,0.26683651004894765],[103.32220614755094,0.26662114880498533],[103.32151143242649,0.2658289572464228],[103.32124422751227,0.26551926156849587],[103.32171622487076,0.2651088735368106],[103.32457156635876,0.26259487855748803],[103.32486191825002,0.2629290010099419]]]]},"properties":{"Id":0,"Persil":"04-03","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '24-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2002621078571, 0.25883366698114024, 103.20985793099415, 0.26900154276781324,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20985793099415,0.2660066087561823],[103.20640537240607,0.26900154276781324],[103.20427979594547,0.2665332584026301],[103.20227071854063,0.26421035982081126],[103.2002621078571,0.2618436555618894],[103.20368437969317,0.25883366698114024],[103.20389370284532,0.25907608160985024],[103.20779725713075,0.26361427228769496],[103.20985793099415,0.2660066087561823]]]]},"properties":{"Id":0,"Persil":"24-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.24195594225753, 0.259473257763596, 103.25116383206162, 0.2692232936250432,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25116383206162,0.26635019767456164],[103.24788129466735,0.2692232936250432],[103.2470074860763,0.268223662707377],[103.24388665737817,0.2646394349255084],[103.24195594225753,0.26241849202401013],[103.24266235815665,0.2617922601842807],[103.24500126413545,0.25974448822827134],[103.24529579802402,0.259473257763596],[103.24535209168944,0.2595406886510489],[103.24763429964327,0.2621998348124221],[103.24934283372235,0.2642122923904312],[103.25116383206162,0.26635019767456164]]]]},"properties":{"Id":0,"Persil":"17-09","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '22-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21328884920105, 0.2603729196680543, 103.22243590563679, 0.2699367033470177,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22243590563679,0.2671336930482332],[103.21921009154012,0.2699367033470177],[103.21328884920105,0.26303043455753755],[103.21635240678957,0.2603729196680543],[103.22243590563679,0.2671336930482332]]]]},"properties":{"Id":0,"Persil":"22-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '29-14', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17174620206573, 0.26039888536731903, 103.18097479384016, 0.2700217747498741,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17536998977425,0.26039888536731903],[103.17549301957646,0.2605327040397745],[103.17572350967747,0.26078395553697425],[103.17578053229093,0.2608868435690351],[103.17830262789138,0.2638334433491538],[103.18097479384016,0.2669345337110418],[103.17741478403097,0.2700217747498741],[103.17726243992128,0.26984698636564464],[103.17465391309919,0.2668606902588237],[103.17174620206573,0.2635443233659107],[103.1719957108063,0.26332479261441905],[103.17488344621151,0.26081834193799275],[103.17536998977425,0.26039888536731903]]]]},"properties":{"Id":0,"Persil":"29-14","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '27-13', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18407012505446, 0.26097835786886375, 103.19362500287694, 0.2708681121172506,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19362500287694,0.2676811488590714],[103.1900014712879,0.2708681121172506],[103.18407012505446,0.2642502512257128],[103.18784303339196,0.26097835786886375],[103.18846602459654,0.2616782566017104],[103.19362500287694,0.2676811488590714]]]]},"properties":{"Id":0,"Persil":"27-13","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '20-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.22590888079931, 0.26108674507049173, 103.23528636353834, 0.27104555211766806,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.23528636353834,0.268045650081405],[103.23187174519443,0.2710057432532185],[103.23182599351682,0.27104555211766806],[103.22834477686342,0.2669589183201994],[103.22590888079931,0.26411590479889135],[103.22939492830005,0.26108674507049173],[103.23528636353834,0.268045650081405]]]]},"properties":{"Id":0,"Persil":"20-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '01-03', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.3312333865871, 0.2536997265622726, 103.34701658869056, 0.27298549709907866,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.33758861066943,0.2640906446094926],[103.33758884788733,0.2640877834656549],[103.33759599852759,0.2639346478890409],[103.33755560685114,0.2638341466004574],[103.3374771808853,0.26377910260775805],[103.33739637466302,0.26375037863887113],[103.3373337911388,0.26371543595183083],[103.33733380891677,0.2635814414998771],[103.33712158610628,0.2634129628150574],[103.33604581229442,0.2622175110180415],[103.33457359396658,0.2605815127731282],[103.3312333865871,0.25676449567602694],[103.33448811589008,0.2536997265622726],[103.34025474321447,0.25607283457093616],[103.34242621349625,0.2603392247824044],[103.34325481712028,0.26491897588042446],[103.34642728902493,0.2688315801877558],[103.34701658869056,0.27298549709907866],[103.34212222286014,0.2698120255886144],[103.34072353645703,0.2650622005558072],[103.33758861066943,0.2640906446094926]]]]},"properties":{"Id":0,"Persil":"01-03","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '25-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.196929975834, 0.2618436555618894, 103.20640537240607, 0.27192015833123023,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20640537240607,0.26900154276781324],[103.20304077996795,0.27192015833123023],[103.20288970213514,0.27174459615533003],[103.19836344599997,0.26645414300895076],[103.19712679170804,0.26500466359531993],[103.196929975834,0.26477435159654544],[103.2002621078571,0.2618436555618894],[103.20227071854063,0.26421035982081126],[103.20427979594547,0.2665332584026301],[103.20640537240607,0.26900154276781324]]]]},"properties":{"Id":0,"Persil":"25-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '18-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.23878818156942, 0.26241849202401757, 103.24788129466735, 0.2720666881060113,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.23878818156942,0.2651907837561609],[103.24195594225755,0.26241849202401757],[103.24388665737818,0.26463943492550523],[103.24700748607631,0.26822366270737813],[103.24788129466735,0.2692232936250841],[103.24463267892102,0.2720666881060113],[103.24399309648224,0.271325021897964],[103.24151890016195,0.268416883093035],[103.23878818156942,0.2651907837561609]]]]},"properties":{"Id":0,"Persil":"18-09","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '30-14', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16872760978994, 0.2635443233659107, 103.17741478403097, 0.272715137837833,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17174620206573,0.2635443233659107],[103.17465391309919,0.2668606902588237],[103.17726243992128,0.26984698636564464],[103.17741478403097,0.2700217747498741],[103.17430895664548,0.272715137837833],[103.17391416925624,0.2722474499235439],[103.17113527264296,0.2689935631625603],[103.16872760978994,0.2661931441303445],[103.16887318607296,0.2660721469764904],[103.16918914003197,0.26579415551384483],[103.17174620206573,0.2635443233659107]]]]},"properties":{"Id":0,"Persil":"30-14","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '23-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20985793099415, 0.26303043455753755, 103.21921009154012, 0.2729012524043436,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.21921009154012,0.2699367033470177],[103.21579835881137,0.2729012524043436],[103.21491526739514,0.27187793772898716],[103.20985793099415,0.2660066087561823],[103.21328884920105,0.26303043455753755],[103.21921009154012,0.2699367033470177]]]]},"properties":{"Id":0,"Persil":"23-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '16-08', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25116383206162, 0.2634119601253983, 103.26057918508235, 0.2734908397655388,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.26057918508235,0.27053001154888234],[103.25722399209685,0.2734908397655388],[103.25289376663298,0.26838119505794694],[103.25116383206162,0.26635019767456164],[103.25452078117814,0.2634119601253983],[103.25659118077854,0.26582720589132425],[103.25859221769264,0.2681660140249674],[103.25871040326393,0.26830414924097434],[103.26057918508235,0.27053001154888234]]]]},"properties":{"Id":0,"Persil":"16-08","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '28-13', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18097479384016, 0.2642502512257128, 103.1900014712879, 0.2736686748539982,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1900014712879,0.2708681121172506],[103.18681725834543,0.2736686748539982],[103.1863255879655,0.27310550972678027],[103.1844695397308,0.27097752131069686],[103.18388171601913,0.27030006831948616],[103.1824448731247,0.26864058738041896],[103.18097479384016,0.26693453371102854],[103.18407012505446,0.2642502512257128],[103.1900014712879,0.2708681121172506]]]]},"properties":{"Id":0,"Persil":"28-13","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '21-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.22243590563681, 0.26411590479889135, 103.23182599351682, 0.2739102817441173,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.23182599351682,0.27104555211766806],[103.22853360002112,0.2739102817441173],[103.22243590563681,0.2671336930482744],[103.22590888079931,0.26411590479889135],[103.22834477686342,0.2669589183201994],[103.23182599351682,0.27104555211766806]]]]},"properties":{"Id":0,"Persil":"21-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-14', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16734917834752, 0.2661931441303445, 103.17430895664548, 0.2738742118255334,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16872760978994,0.2661931441303445],[103.17113527264296,0.2689935631625603],[103.17391416925624,0.2722474499235439],[103.17430895664548,0.272715137837833],[103.17297237730618,0.2738742118255334],[103.16734917834752,0.2673475769998348],[103.16747926547254,0.26723071688721883],[103.16872760978994,0.2661931441303445]]]]},"properties":{"Id":0,"Persil":"31-14","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '05-03', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.31788176551294, 0.26551926156849587, 103.32407731652826, 0.27407510514705263,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.32151143242649,0.2658289572464228],[103.32220614755094,0.26662114880498533],[103.32231307203301,0.26683651004894765],[103.32240813222268,0.26690830529686554],[103.32255073548582,0.26692028858301864],[103.32270520304135,0.2670758379089845],[103.32282401125664,0.26729120086304675],[103.32290717797454,0.2674347767246008],[103.32307353414764,0.26755443664248696],[103.32320423746872,0.26768605537377066],[103.32332306680085,0.26774589025781703],[103.32339435952582,0.26781768230580694],[103.32340621724863,0.26800910322152266],[103.32352504333262,0.2680928655408924],[103.32357850554907,0.2682005462675342],[103.3236854487036,0.2682783251115395],[103.32375079548062,0.2683800256379264],[103.32380426339401,0.26844583340816264],[103.32388149310376,0.2685535174405275],[103.32389929671919,0.268715029959205],[103.32384035778921,0.26875485099319585],[103.32375120763392,0.26891634872158576],[103.32373929775827,0.2691077663896292],[103.32372144108444,0.2693350743530179],[103.32372142309693,0.2694666751281689],[103.32375111038603,0.2696281892894777],[103.32385802730676,0.2698973875399043],[103.32393525285202,0.27003498090268924],[103.32399653521824,0.270166291114149],[103.32405831827108,0.270257223884857],[103.32407731652826,0.27037207813320646],[103.32407729814702,0.27050607167403745],[103.32406777538152,0.27062092195782106],[103.32396317863808,0.2707644719075241],[103.32382055059055,0.27093194395865383],[103.32371119835689,0.27108984965669264],[103.32366838458401,0.27132433233994097],[103.32367311831615,0.2714678974811576],[103.32367309457999,0.2716401748547716],[103.32364454388289,0.27185551758451987],[103.32363500980783,0.2720517210380815],[103.32358961790864,0.27230933316129374],[103.32350042855336,0.27275197778038385],[103.32341126313774,0.2730211486374482],[103.32329238913601,0.2732843334409908],[103.32317947192226,0.273439845716284],[103.3229774141108,0.273685073194522],[103.32285260314694,0.27391236595247015],[103.32273206938953,0.27407510514705263],[103.32184964591224,0.273047698029004],[103.320114898295,0.2710375550195938],[103.31815704868701,0.2687751502826034],[103.31788176551294,0.26844281851884927],[103.32124422751227,0.26551926156849587],[103.32151143242649,0.2658289572464228]]]]},"properties":{"Id":0,"Persil":"05-03","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '26-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19362500287694, 0.26477435159654544, 103.20304077996795, 0.2747943247066923,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20304077996795,0.27192015833123023],[103.19972741545608,0.2747943247066923],[103.19716869326248,0.271813699781187],[103.19561731220092,0.2699993719327062],[103.19362500287694,0.2676811488590714],[103.196929975834,0.26477435159654544],[103.19712679170804,0.26500466359531993],[103.19836344599997,0.26645414300895076],[103.20288970213514,0.27174459615533003],[103.20304077996795,0.27192015833123023]]]]},"properties":{"Id":0,"Persil":"26-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '24-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20640537240607, 0.2660066087561823, 103.21579835881137, 0.2758837738141763,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.21579835881137,0.2729012524043436],[103.21236592865891,0.2758837738141763],[103.21169028314581,0.27509466055848997],[103.2098869042588,0.27301659358353],[103.20710660109754,0.26981583213609933],[103.20640537240607,0.26900154276781324],[103.20985793099415,0.2660066087561823],[103.21491526739514,0.27187793772898716],[103.21579835881137,0.2729012524043436]]]]},"properties":{"Id":0,"Persil":"24-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-08', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25047197555217, 0.27075248291549636, 103.2540358169618, 0.2743046998794162,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2540358169618,0.2727727138137225],[103.25229905587221,0.2743046998794162],[103.25202053564638,0.27398014672727466],[103.2508152430269,0.2725925316210805],[103.25047197555217,0.2721973389792143],[103.25206679001762,0.27075248291549636],[103.2540358169618,0.2727727138137225]]]]},"properties":{"Id":0,"Persil":"17-08","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '29-13', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17741478403094, 0.26693453371102854, 103.18681725834543, 0.2767511902356982,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18681725834543,0.2736686748539982],[103.18331245360966,0.2767511902356982],[103.18269137161177,0.27603975111742396],[103.17984900626288,0.2728146253178327],[103.17741478403094,0.27002177474985795],[103.18097479384016,0.26693453371102854],[103.1824448731247,0.26864058738041896],[103.18388171601913,0.27030006831948616],[103.1844695397308,0.27097752131069686],[103.1863255879655,0.27310550972678027],[103.18681725834543,0.2736686748539982]]]]},"properties":{"Id":0,"Persil":"29-13","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '06-03', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.31451432528033, 0.26844281851884927, 103.32273206938953, 0.27681893912593947,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.31815704868701,0.2687751502826034],[103.320114898295,0.2710375550195937],[103.32184964591224,0.273047698029004],[103.32273206938953,0.27407510514705263],[103.32258814812337,0.2742114211824844],[103.32251089210087,0.2742951561783689],[103.32220782988463,0.274486532560917],[103.32212462865175,0.27459419408102637],[103.32198200535115,0.27472577458173336],[103.32172053792888,0.27490519302383043],[103.32153037631521,0.2750606941244879],[103.321108454141,0.2754135632437986],[103.3209182942065,0.2755571005462608],[103.3207043600928,0.2757484891945402],[103.32050230300113,0.275987734233701],[103.32018140937578,0.2762209804625729],[103.31936890375417,0.27681893912593947],[103.31745005278682,0.2747436864973407],[103.31604324035284,0.27317385477765166],[103.31477495266176,0.271678305735203],[103.31451432528033,0.2714161976317756],[103.31691047414465,0.2692873243104291],[103.31788176551296,0.26844281851884927],[103.31815704868701,0.2687751502826034]]]]},"properties":{"Id":0,"Persil":"06-03","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '22-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21921009154012, 0.26713369304827433, 103.22853360002111, 0.2768765894819573,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22853360002111,0.2739102817441173],[103.22847822590757,0.2739584629678153],[103.22514550344884,0.2768463487044],[103.22511038198999,0.2768765894819573],[103.22324150807299,0.2746387887383887],[103.21921009154012,0.26993670334701597],[103.22243590563679,0.26713369304827433],[103.22853360002111,0.2739102817441173]]]]},"properties":{"Id":0,"Persil":"22-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '27-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1900014712879, 0.2676811488590714, 103.19972741545608, 0.27786358540839406,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19972741545608,0.2747943247066923],[103.19618912986168,0.27786358540839406],[103.19571018536773,0.2773212226472799],[103.19526003138887,0.27678669165283],[103.19469413233146,0.27615572236531993],[103.19162257131438,0.2726768505997969],[103.1900014712879,0.2708681121172506],[103.19362500287694,0.2676811488590714],[103.19561731220092,0.2699993719327062],[103.19716869326248,0.271813699781187],[103.19972741545608,0.2747943247066923]]]]},"properties":{"Id":0,"Persil":"27-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '02-03', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.32791096212293, 0.25676449567602694, 103.33604581229442, 0.26398481440444327,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.32791096212293,0.2596552524896175],[103.32864319567427,0.25900467892827483],[103.32997670053118,0.2578922275880351],[103.3312333865871,0.25676449567602694],[103.33457359396658,0.2605815127731282],[103.33604581229442,0.2622175110180415],[103.33596477436507,0.26237194830227645],[103.33579292074572,0.2624749334411362],[103.33574299779806,0.2625574768396924],[103.33565742672134,0.26261489151510586],[103.3356182025292,0.26267231240055733],[103.33551385147696,0.2627565234131475],[103.3354282759663,0.262847436652023],[103.33530943401333,0.2628761337689921],[103.33520959412198,0.26299575814236326],[103.33513353390725,0.26302446099187266],[103.33505271636302,0.2630818762635012],[103.33505270747986,0.263148873411535],[103.33499565882968,0.2631967208493039],[103.33495286821548,0.26326371224281886],[103.33485921596146,0.26332256142481875],[103.33477364536844,0.2633763869023382],[103.33468807048766,0.26346251456482456],[103.33447772608261,0.26346966451719733],[103.33430301834453,0.26358808234221937],[103.3342067604459,0.26358089111468763],[103.33408910549633,0.2636203557110164],[103.33391084552188,0.26364186648054766],[103.33379318820091,0.26369927671749455],[103.33361136979224,0.2636705391677002],[103.33334757176577,0.26350181450631127],[103.33324735240892,0.26349641731024614],[103.3331611833087,0.2635831429979377],[103.33309879215435,0.2635921074126363],[103.33300370900994,0.2636878047096523],[103.33295023031238,0.2636997612623104],[103.33286704052225,0.26372367757048987],[103.33276898682814,0.26381638350650205],[103.33269767646213,0.26387320175539025],[103.33245404702852,0.2639599061384952],[103.33233381928446,0.26398481440444327],[103.33226964964756,0.26396327097121247],[103.33216982989777,0.26393215171780343],[103.33204624447386,0.263886672747957],[103.33199395927923,0.2638603454209231],[103.33195356807848,0.2637574516516453],[103.33189891313495,0.2636784834768108],[103.33182524348275,0.26360429824405285],[103.33172780019423,0.2635755720842395],[103.33164936174386,0.263616238273658],[103.33155903249325,0.2637095433779609],[103.33149089599215,0.2637759936066682],[103.33140912681581,0.2637210980770037],[103.33112393877528,0.2635487815400799],[103.33098851228026,0.26318267246316485],[103.33064632118467,0.26271604011251465],[103.33036114653207,0.262443228290836],[103.33004746983765,0.2620268477618879],[103.32962920716503,0.2616762539286682],[103.32883905773421,0.26075494008370104],[103.32821882526834,0.2600444743533265],[103.32791096212293,0.2596552524896175]]]]},"properties":{"Id":0,"Persil":"02-03","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '25-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20304077996795, 0.26900154276781324, 103.21236592865891, 0.2788509924780053,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.21236592865891,0.2758837738141763],[103.20898564911309,0.2788509924780053],[103.20747825101776,0.27708811327991373],[103.20589491689965,0.27524717166184043],[103.20425310022857,0.2733289535655561],[103.20304077996795,0.27192015833123023],[103.20640537240607,0.26900154276781324],[103.20710660109754,0.26981583213609933],[103.2098869042588,0.27301659358353],[103.21169028314581,0.27509466055848997],[103.21236592865891,0.2758837738141763]]]]},"properties":{"Id":0,"Persil":"25-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '18-08', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.24463267892102, 0.2692232936250841, 103.25399873954719, 0.2791179568459628,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.24463267892102,0.2720666881060113],[103.24788129466735,0.2692232936250841],[103.24905266003442,0.27056332874391037],[103.25202053564637,0.27398014672727466],[103.25399873954719,0.2762853037316754],[103.25398414895197,0.2762979454750081],[103.25310704762623,0.27706585715121473],[103.25239554458726,0.2776694972846893],[103.25071131383237,0.2791179568459628],[103.25042456110519,0.2787864943167576],[103.24695062651963,0.274754607302435],[103.24463267892102,0.2720666881060113]]]]},"properties":{"Id":0,"Persil":"18-08","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '30-13', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17430895664546, 0.27002177474985795, 103.18331245360966, 0.2795513850110087,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18331245360966,0.2767511902356982],[103.1801286329313,0.2795513850110087],[103.17976679736728,0.2791296929663453],[103.17735350695042,0.2763218943612558],[103.17430895664546,0.27271513783781903],[103.17741478403094,0.27002177474985795],[103.17984900626288,0.2728146253178327],[103.18269137161177,0.27603975111742396],[103.18331245360966,0.2767511902356982]]]]},"properties":{"Id":0,"Persil":"30-13","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '23-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21579835881137, 0.26993670334701597, 103.22511038198999, 0.27978449516275294,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22511038198999,0.2768765894819573],[103.22178032319262,0.2797438782899228],[103.22173275040463,0.27978449516275294],[103.21846700661742,0.27599365177589824],[103.21579835881137,0.27290125240435253],[103.21921009154012,0.26993670334701597],[103.22324150807299,0.2746387887383887],[103.22511038198999,0.2768765894819573]]]]},"properties":{"Id":0,"Persil":"23-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '28-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18681725834543, 0.2708681121172506, 103.19618912986168, 0.28071271026817995,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19618912986168,0.27786358540839406],[103.19290460631235,0.28071271026817995],[103.1918581195033,0.27949881599685816],[103.19119210777531,0.2787269917404491],[103.19086202066234,0.2783340804528523],[103.19024357680371,0.27761618979123565],[103.18958054594005,0.2768615608054003],[103.1884501878994,0.275560340230958],[103.18763909405334,0.2746100159173937],[103.18681725834543,0.2736686748539982],[103.1900014712879,0.2708681121172506],[103.19162257131438,0.2726768505997969],[103.19469413233146,0.27615572236531993],[103.19526003138887,0.27678669165283],[103.19571018536773,0.2773212226472799],[103.19618912986168,0.27786358540839406]]]]},"properties":{"Id":0,"Persil":"28-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '07-03', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.31119702020419, 0.2714161976317756, 103.31936890375417, 0.2808660105817687,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.31477495266176,0.271678305735203],[103.31604324035284,0.27317385477765166],[103.31745005278682,0.2747436864973407],[103.31936890375417,0.27681893912593947],[103.31884787427266,0.2775017015859825],[103.31825830871749,0.2784395691819378],[103.3177257846726,0.2793774444002123],[103.31692527453266,0.2808660105817687],[103.31418746623503,0.2777915609430841],[103.31306107259503,0.2765136822035244],[103.31139342968272,0.2745809581736826],[103.31119702020419,0.27435460231857545],[103.31284178836253,0.27290216992222516],[103.31451432528033,0.2714161976317756],[103.31477495266176,0.271678305735203]]]]},"properties":{"Id":0,"Persil":"07-03","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '26-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19972741545608, 0.27192015833123023, 103.20898564911309, 0.281750839484677,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20898564911309,0.2788509924780053],[103.20569509889977,0.281750839484677],[103.20546855501463,0.28150109510874816],[103.20422924067523,0.28005273815876025],[103.20200088232848,0.27744851380065577],[103.20045388959322,0.27564058717737305],[103.19972741545608,0.2747943247066923],[103.20304077996795,0.27192015833123023],[103.20425310022857,0.2733289535655561],[103.20589491689965,0.27524717166184043],[103.20747825101776,0.27708811327991373],[103.20898564911309,0.2788509924780053]]]]},"properties":{"Id":0,"Persil":"26-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '24-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21236592865893, 0.27290125240435253, 103.22173275040463, 0.2827511103643025,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22173275040463,0.27978449516275294],[103.218258074953,0.2827511103643025],[103.21710236778789,0.28141566455932737],[103.21236592865893,0.27588377381419055],[103.21579835881138,0.27290125240435253],[103.21846700661742,0.27599365177589824],[103.22173275040463,0.27978449516275294]]]]},"properties":{"Id":0,"Persil":"24-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '05-06', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.29820228306366, 0.24220762526305856, 103.30907922416081, 0.2543625874350376,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.30907922416081,0.2514198696853695],[103.30573108074552,0.2543625874350376],[103.2994993026488,0.2471345717857176],[103.29820228306366,0.24565619196134275],[103.30085812543197,0.24220762526305856],[103.30216425944413,0.24340541186961462],[103.30907922416081,0.2514198696853695]]]]},"properties":{"Id":0,"Persil":"05-06","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', 'Rawa', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25509105734525, 0.2702903293823356, 103.2809036429013, 0.29900344574197024,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25722399209684,0.27349083976554184],[103.26057918508235,0.27053001154888406],[103.26085271649141,0.2702903293823356],[103.26262417888618,0.27231199273887263],[103.26618956792406,0.27638096689819586],[103.26962920820354,0.28027546023793914],[103.2718466351012,0.28282828374590724],[103.27182268498473,0.28286334299391563],[103.27177112998469,0.28295183999390533],[103.27172564598473,0.28303729199391287],[103.27168015498468,0.2831196959938563],[103.27162556898467,0.283217351993885],[103.27157402198466,0.28330584999383923],[103.27151944198467,0.28338825199389034],[103.2714587939847,0.2834706459939349],[103.27139814998466,0.2835438849938975],[103.27133750698465,0.28360491899390683],[103.27127686398468,0.28366900599388617],[103.27120105898467,0.28372697999389884],[103.27111313498466,0.2837971699938943],[103.27104339498463,0.28385209699386266],[103.27099488198463,0.2838917599938933],[103.27093424098464,0.2839375379938645],[103.27087359898465,0.2839894099938982],[103.27080689398461,0.2840443369939175],[103.27072199898463,0.2841053649938842],[103.27065529698463,0.28415114099388644],[103.2705764639846,0.2841999619939349],[103.27050369798467,0.28423962299388306],[103.27041880498463,0.2842884419938798],[103.27030662798461,0.28435252299388053],[103.27020960498457,0.28440744699382897],[103.2700384479846,0.2846489539938632],[103.26990099998459,0.28484289099386834],[103.2698675829846,0.28492080999388625],[103.26981868998459,0.28504653899382854],[103.26979560498458,0.28509436599390475],[103.26975215198458,0.2851872879938665],[103.26969783398455,0.2852993489938544],[103.26967474998459,0.2853553779938214],[103.26961771498452,0.2854920289938522],[103.26955117598453,0.2856437199938677],[103.26951314998456,0.2857175139938705],[103.26946019198454,0.2858022399938851],[103.26940860198454,0.2858828619938304],[103.26935971498453,0.285956655993867],[103.26931083798458,0.286029074993839],[103.26926331198455,0.28608783999385323],[103.26920764498452,0.2861479589938496],[103.26913161298455,0.2862203829938914],[103.26905829598454,0.28628323799386296],[103.26898634498453,0.2863406259938379],[103.2689225309845,0.2863925509938225],[103.26886958198449,0.28643353599385823],[103.2688084819845,0.286485460993829],[103.26873517298446,0.28655241399384546],[103.26867135898452,0.2866166379938613],[103.2686156939845,0.28667949799388937],[103.26855323698449,0.2867478179938176],[103.2685002839845,0.28680658199382264],[103.26843646598452,0.2868803639938223],[103.26837944298448,0.2869486939937961],[103.26832648998452,0.28700881499380515],[103.26828032798447,0.2870648369938167],[103.26823687898451,0.2871167669937836],[103.26818935498446,0.2871700599938361],[103.26813639898445,0.2872301799938358],[103.26809023898447,0.2872821059937707],[103.26804271998442,0.2873381309938559],[103.26799791498449,0.2873941569938255],[103.26791101598448,0.28751577399382205],[103.26787299098444,0.2875786339938147],[103.26782818298445,0.2876537949938008],[103.26777115298445,0.28776858899380137],[103.26771547998446,0.28786971099379877],[103.26771236498446,0.2879210479937781],[103.26771452598445,0.28794603399380586],[103.26772530998444,0.2879710219937382],[103.26774472698445,0.28799491599380517],[103.26776203498441,0.2880042689937927],[103.26778896298441,0.28801882499379033],[103.26788175998449,0.2880536009937966],[103.26793354998446,0.28807967899373516],[103.26802309698446,0.28814378299382637],[103.26804160098445,0.28815309999377897],[103.26806842098448,0.2881666059938203],[103.26817739098448,0.28821767899379264],[103.26828852898447,0.28825463099375376],[103.2683322379845,0.28825875799379336],[103.26835758698451,0.2882611599938422],[103.26843420198445,0.2882568209937716],[103.26849139698447,0.28824271499378196],[103.26856153798452,0.28821665399379304],[103.26860901298448,0.288209055993771],[103.26834667898446,0.2881663669937937],[103.26826658298448,0.28814175799381864],[103.26821228598445,0.28812124799380473],[103.26817292898447,0.28809937699380134],[103.26811048898445,0.28804743099379876],[103.26808412098451,0.28800099099380483],[103.26805938598447,0.28793032399379964],[103.2680567199845,0.2878509169938048],[103.26807065998445,0.287790626993786],[103.26809906398445,0.2877338759938396],[103.26812938498446,0.28770030499381777],[103.2681748669845,0.28763316699376185],[103.26824764098447,0.28753856799384025],[103.26829009398448,0.2874714299938055],[103.26836893398449,0.2873615669937997],[103.26844170698448,0.2872700159937842],[103.2684750669845,0.28722423599380714],[103.26854784198444,0.28713574199384856],[103.26862667798447,0.28704113499381173],[103.2687085429845,0.2869465379938093],[103.26879344498452,0.2868549889938454],[103.26884802398452,0.2867970039938099],[103.26889653698449,0.28674817799381885],[103.26894808698455,0.28669935299385746],[103.26902691898451,0.2866383219937937],[103.2690966499845,0.2865925579938142],[103.26917245298452,0.28654984199385364],[103.26926341198453,0.28649185999389953],[103.26930585898452,0.2864644009938265],[103.26936346498456,0.2864155769938368],[103.26942714598455,0.28634844299387885],[103.26949081998451,0.2862446819938582],[103.26953631298458,0.2861561749937844],[103.26957573198456,0.28608293099384846],[103.26961516098454,0.2860005359938607],[103.26964244998453,0.2859394989938741],[103.26966974898457,0.28586929899383695],[103.26970614898457,0.28574417599387814],[103.26972737498456,0.2856800799938186],[103.2697546739846,0.28561599499381424],[103.26978196498455,0.2855488559938564],[103.26982745898457,0.2854572999939066],[103.26988810898457,0.2853382749938867],[103.26993359198461,0.2852589279939054],[103.26997301998456,0.28519178799381245],[103.27005792698456,0.2850391959939081],[103.27012766498463,0.2849507019938785],[103.27016102198465,0.28492323299387873],[103.27018830698461,0.28488967099383034],[103.27023379398457,0.2848438909938399],[103.27028837098457,0.28479812199385357],[103.27034597698459,0.2847523469938626],[103.27039752398457,0.2847126819938711],[103.27045816298465,0.28467300899390247],[103.27051576498467,0.28463944899387705],[103.27059763298463,0.28458757299386117],[103.27066736298463,0.2845448529938879],[103.27072497498465,0.2845082369939043],[103.27079470498462,0.28446551999383457],[103.27086444598464,0.2844166959938414],[103.27094327698467,0.28436787699386856],[103.27103726098467,0.28431600899391135],[103.27110699998468,0.2842763379939082],[103.27122221498468,0.28420920999387916],[103.27127375298465,0.28417564899382974],[103.27134955798468,0.28412377299389463],[103.27141928998465,0.2840780049938587],[103.27149205498468,0.28403528799384303],[103.27155573098469,0.28398951299389125],[103.27165578198468,0.28391627799387037],[103.2717012679847,0.28387355399385883],[103.27177403898466,0.2838064209938863],[103.27183468098474,0.2837453879939055],[103.27188622598467,0.28368741199389846],[103.2719347399847,0.2836294239938702],[103.27198022798471,0.28356838899392317],[103.2720317729847,0.2835012519939161],[103.2720681609847,0.2834402169938707],[103.27210152298471,0.2833791799938985],[103.2721379139847,0.2833089919939611],[103.27216823998472,0.28324795499385613],[103.2721845508061,0.2832173107902005],[103.27272611582383,0.2838407900324794],[103.27574022032059,0.2871014809300753],[103.27866843376388,0.29062248896512904],[103.27858224032211,0.2906945638005381],[103.2786569357258,0.2907810155364866],[103.2809036429013,0.29405240672679334],[103.27770596547413,0.29707158288097096],[103.27670788556014,0.29621006042867365],[103.27333253188759,0.29900344574197024],[103.2715608819863,0.29696883025372217],[103.27459160549233,0.29429309167448736],[103.27393373326194,0.29344983099527505],[103.2708471994457,0.29614921692675467],[103.2693739284887,0.29445727238749875],[103.2688630089553,0.29401454805349386],[103.2667951594235,0.2948755862308687],[103.26594681941442,0.2939943528324877],[103.26505560495232,0.29372503828575386],[103.26413472849708,0.2931566359488179],[103.26312902672652,0.2918427456473325],[103.26303573468488,0.2917208651491748],[103.2626497851286,0.2900160314622569],[103.26119439774385,0.2878624097373915],[103.26101630537448,0.2868155924349488],[103.25936015827871,0.2841893938579592],[103.26001588827182,0.28314741262221393],[103.26003767100312,0.2831127989636313],[103.25784492756394,0.2806461475867682],[103.25885530749217,0.27980791071281097],[103.25642014498366,0.27691681412916247],[103.25509105734525,0.2753388851628552],[103.25722399209684,0.27349083976554184]]]]},"properties":{"Id":0,"Persil":"Rawa","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '29-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18331245360966, 0.2736686748539982, 103.19290460631235, 0.28373701766939935,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19290460631235,0.28071271026817995],[103.18941811477393,0.28373701766939935],[103.187981275449,0.28209728910177645],[103.18662607254485,0.28054689325360055],[103.18331245360966,0.2767511902356982],[103.18681725834543,0.2736686748539982],[103.18763909405334,0.2746100159173937],[103.1884501878994,0.275560340230958],[103.18958054594005,0.2768615608054003],[103.19024357680371,0.27761618979123565],[103.19086202066234,0.2783340804528523],[103.19119210777531,0.2787269917404491],[103.1918581195033,0.27949881599685816],[103.19290460631235,0.28071271026817995]]]]},"properties":{"Id":0,"Persil":"29-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '11-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2916821923365, 0.2761276834914246, 103.29934114846682, 0.2842070031165019,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.29934114846682,0.2811942796820605],[103.29606907888761,0.2842070031165019],[103.29174803457363,0.2792452090336107],[103.2916821923365,0.27917205097303965],[103.29321004918769,0.27769742679490966],[103.29497486156016,0.2761276834914246],[103.29510706656274,0.2762843786589965],[103.29676318570581,0.27821011032651827],[103.29934114846682,0.2811942796820605]]]]},"properties":{"Id":0,"Persil":"11-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '08-03', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.30789795017243, 0.2743546023185755, 103.31740385051597, 0.28428975166088394,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.30789795017243,0.27716065984173544],[103.3084281226124,0.2767729707144577],[103.31109086803525,0.27444834117887756],[103.3111970202042,0.2743546023185755],[103.31139342968272,0.2745809581736826],[103.31306107259506,0.2765136822035244],[103.31418746623503,0.2777915609430841],[103.31692527453265,0.2808660105817688],[103.31740385051597,0.28140343311318483],[103.31407734918477,0.28428975166088394],[103.31353717802693,0.28366299428515224],[103.31065128271385,0.28030588852014726],[103.30789795017243,0.27716065984173544]]]]},"properties":{"Id":0,"Persil":"08-03","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '27-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19618912986168, 0.2747943247066923, 103.20569509889977, 0.28470761962794444,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20390746348525,0.2832634369218649],[103.20219422072796,0.28470761962794444],[103.19739960311745,0.27923434166917555],[103.19618912986168,0.27786358540839406],[103.19972741545608,0.2747943247066923],[103.20045388959322,0.27564058717737305],[103.20200088232848,0.27744851380065577],[103.20422924067523,0.28005273815876025],[103.20546855501463,0.28150109510874816],[103.20569509889977,0.281750839484677],[103.20390746348525,0.2832634369218649]]]]},"properties":{"Id":0,"Persil":"27-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '25-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20898564911307, 0.2773256175396835, 103.21674899576145, 0.28573405490463155,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.21674899576145,0.2840908918870916],[103.21491802173145,0.2857188037569652],[103.21490063801038,0.28573405490463155],[103.21396792952352,0.2846573667329207],[103.2133534622435,0.28394632940389003],[103.21202802197863,0.28241701279908105],[103.21074127145933,0.2808975856551495],[103.21001826404608,0.2800586215346453],[103.20898564911307,0.2788509924780079],[103.21072337033314,0.2773256175396835],[103.21674899576145,0.2840908918870916]]]]},"properties":{"Id":0,"Persil":"25-10","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '18-07', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2535450500684, 0.28087905833896887, 103.25836317645002, 0.2860385218331482,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25522098635791,0.28087905833896887],[103.25836317645002,0.28457777044017424],[103.25667534293973,0.2860385218331482],[103.25638696278789,0.2857027712228648],[103.25407823376777,0.2830098458175676],[103.2535450500684,0.28239352744719176],[103.25522098635791,0.28087905833896887]]]]},"properties":{"Id":0,"Persil":"18-07","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '30-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1801286329313, 0.2767511902356982, 103.18941811477393, 0.28657253918110737,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18941811477393,0.28373701766939935],[103.18614924652132,0.28657253918110737],[103.18563329514194,0.28597089786274016],[103.18268489863391,0.2825305242706415],[103.1801286329313,0.2795513850110087],[103.18331245360966,0.2767511902356982],[103.18662607254485,0.28054689325360055],[103.187981275449,0.28209728910177645],[103.18941811477393,0.28373701766939935]]]]},"properties":{"Id":0,"Persil":"30-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '12-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.28842519788766, 0.27917205097303965, 103.29606907888761, 0.28714478736596205,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.29606907888761,0.2842070031165019],[103.29493695394044,0.2851966887824049],[103.2931960204147,0.28672791867922937],[103.2927325573236,0.28714478736596205],[103.29237053094673,0.2867262464458651],[103.28911497968112,0.28302919759030254],[103.28906626115848,0.2830016743231885],[103.28897357017283,0.28299687515891336],[103.28889751440657,0.2830040419557701],[103.28884285218675,0.28298967764770516],[103.2887953193961,0.28298009979509114],[103.28875491989145,0.28294898872134244],[103.28872878099519,0.28291548706876635],[103.28861234151205,0.282783871400781],[103.2885893422315,0.2827342593876472],[103.28857603504215,0.2827179870682446],[103.28854846773724,0.2827007555535495],[103.28853040825065,0.2826768258970689],[103.2885304128752,0.28264524228928073],[103.28853525326106,0.28259234843880476],[103.28854951982066,0.28254928199794743],[103.2885673502177,0.2825145905267807],[103.28858874585306,0.28247870323487717],[103.28860538859442,0.2824392261907353],[103.28860420444022,0.28241051364270076],[103.28845966953124,0.28230528289596213],[103.28842519788766,0.28225668033133494],[103.28882220406368,0.281932385617918],[103.2916821923365,0.27917205097303965],[103.29174803457363,0.2792452090336107],[103.29606907888761,0.2842070031165019]]]]},"properties":{"Id":0,"Persil":"12-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '28-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19290460631235, 0.27786358540839406, 103.20219422072796, 0.28761154229841995,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20219422072796,0.28470761962794444],[103.19885244818815,0.28761154229841995],[103.19871064840756,0.28744757368268337],[103.19290460631235,0.28071271026817995],[103.19618912986168,0.27786358540839406],[103.19739960311745,0.27923434166917555],[103.20219422072796,0.28470761962794444]]]]},"properties":{"Id":0,"Persil":"28-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '26-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2056950988998, 0.2788509924780079, 103.21490063801038, 0.2886184474964737,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.21490063801038,0.28573405490463155],[103.21161291315241,0.2886184474964737],[103.21111862089343,0.2880860345905261],[103.20894461065707,0.28552636937373227],[103.2076782625393,0.2840481669414806],[103.20674696041051,0.2829714036233453],[103.20616807553297,0.2822968897574208],[103.20601912157068,0.2821050705033746],[103.20588795855491,0.2819385257848109],[103.20578720375607,0.2818523768680323],[103.2056950988998,0.2817508394846869],[103.20898564911307,0.2788509924780079],[103.21001826404608,0.2800586215346453],[103.21074127145933,0.2808975856551495],[103.21202802197863,0.28241701279908105],[103.2133534622435,0.28394632940389003],[103.21396792952352,0.2846573667329207],[103.21490063801038,0.28573405490463155]]]]},"properties":{"Id":0,"Persil":"26-10","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '13-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.28495227247421, 0.28225668033133494, 103.2927325573236, 0.2901085409591111,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2927325573236,0.28714478736596205],[103.29198040588423,0.28782132053652504],[103.28933608649544,0.2901085409591111],[103.2882065558011,0.28881787445027857],[103.28522382062049,0.2854016125407368],[103.28495227247421,0.2850935352242517],[103.28842519788766,0.28225668033133494],[103.28845966953124,0.28230528289596213],[103.28860420444022,0.28241051364270076],[103.28860538859442,0.2824392261907353],[103.28858874585306,0.28247870323487717],[103.2885673502177,0.2825145905267807],[103.28854951982066,0.28254928199794743],[103.28853525326106,0.28259234843880476],[103.2885304128752,0.28264524228928073],[103.28853040825065,0.2826768258970689],[103.28854846773724,0.2827007555535495],[103.28857603504215,0.2827179870682446],[103.2885893422315,0.2827342593876472],[103.28861234151205,0.282783871400781],[103.28872878099519,0.28291548706876635],[103.28875491989145,0.28294898872134244],[103.2887953193961,0.28298009979509114],[103.28884285218675,0.28298967764770516],[103.28889751440657,0.2830040419557701],[103.28897357017283,0.28299687515891336],[103.28906626115848,0.2830016743231885],[103.28911497968112,0.28302919759030254],[103.29237053094673,0.2867262464458651],[103.2927325573236,0.28714478736596205]]]]},"properties":{"Id":0,"Persil":"13-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '29-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18941811477393, 0.28071271026817995, 103.19885244818815, 0.29055831634103296,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19885244818815,0.28761154229841995],[103.19546134928706,0.29055831634103296],[103.19301313832003,0.28781447731735577],[103.19025357999186,0.28469045603250315],[103.18941811477393,0.28373701766939935],[103.19290460631235,0.28071271026817995],[103.19871064840756,0.28744757368268337],[103.19885244818815,0.28761154229841995]]]]},"properties":{"Id":0,"Persil":"29-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '08-02', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.31407734918477, 0.28045798941466393, 103.32198822308537, 0.2910491991518455,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.31407734918477,0.28428975166088394],[103.31740385051597,0.28140343311318483],[103.31818940664022,0.28045798941466393],[103.31984845107324,0.2842735451918791],[103.32164952979142,0.28841577855866485],[103.32198822308537,0.28922871008969586],[103.32179611713357,0.2893822651441768],[103.31989253619159,0.2910491991518455],[103.3191567774538,0.2901976468531741],[103.31634902782397,0.2869255702818172],[103.31407734918477,0.28428975166088394]]]]},"properties":{"Id":0,"Persil":"08-02","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '27-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2039074634853, 0.2817508394846869, 103.21161291315241, 0.2900805092098351,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2039074634853,0.28326343692186884],[103.2056950988998,0.2817508394846869],[103.20578720375607,0.2818523768680323],[103.20588795855491,0.2819385257848109],[103.20601912157068,0.2821050705033746],[103.20616807553297,0.2822968897574208],[103.20674696041051,0.2829714036233453],[103.2076782625393,0.2840481669414806],[103.20894461065707,0.28552636937373227],[103.21111862089343,0.2880860345905261],[103.21161291315241,0.2886184474964737],[103.21152719550648,0.288693649298587],[103.20992802704151,0.2900805092098351],[103.2039074634853,0.28326343692186884]]]]},"properties":{"Id":0,"Persil":"27-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '18-06', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2582229286198, 0.2831474126221971, 103.26312902672652, 0.29255978741915334,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25836317645002,0.2845777704401574],[103.26001588827182,0.2831474126221971],[103.25936015827871,0.2841893938579592],[103.26101630537448,0.2868155924349657],[103.26119439774385,0.2878624097373915],[103.26264978512863,0.29001603146229066],[103.26303573468488,0.29172086514919165],[103.26312902672652,0.2918427456473325],[103.26230493235,0.29255978741915334],[103.26190687617654,0.2920958401892238],[103.25891463961031,0.2886456573811547],[103.2582229286198,0.28784032163103673],[103.25991916231263,0.28638294518233715],[103.25836317645002,0.2845777704401574]]]]},"properties":{"Id":0,"Persil":"18-06","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '30-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18614924652132, 0.28373701766939935, 103.19546134928706, 0.2934929970827536,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19546134928706,0.29055831634103296],[103.19208415317857,0.2934929970827536],[103.19183654631043,0.2932165936653924],[103.18969210319304,0.2907038070903271],[103.18614924652132,0.28657253918110737],[103.18941811477393,0.28373701766939935],[103.19025357999186,0.28469045603250315],[103.19301313832003,0.28781447731735577],[103.19546134928706,0.29055831634103296]]]]},"properties":{"Id":0,"Persil":"30-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '28-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20077989521538, 0.2851276145523834, 103.2082089408353, 0.2931555595171099,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20256213734774,0.2851276145523834],[103.20496066786467,0.2878656588790645],[103.2071465137832,0.2903705315614923],[103.2082089408353,0.29157136336099404],[103.20814001446436,0.2916311387546037],[103.20640091971889,0.2931555595171099],[103.20077989521538,0.286677611449422],[103.20256213734774,0.2851276145523834]]]]},"properties":{"Id":0,"Persil":"28-10","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '14-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.28145989159624, 0.2850935352242517, 103.28933608649544, 0.2930418033791303,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.28933608649544,0.2901085409591111],[103.28594827589221,0.2930418033791303],[103.2817073012228,0.28798412941022256],[103.28145989159624,0.28767541394974083],[103.28424813795611,0.2856687053010601],[103.28495227247421,0.2850935352242517],[103.28522382062049,0.2854016125407368],[103.2882065558011,0.28881787445027857],[103.28933608649544,0.2901085409591111]]]]},"properties":{"Id":0,"Persil":"14-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '29-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19721348674382, 0.2889549230512368, 103.20484492995179, 0.2973967086215136,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20001659959904,0.2889549230512368],[103.20054008261562,0.28955515659734815],[103.20484492995179,0.29451947503583953],[103.20479079227304,0.2945669298126661],[103.20151738826713,0.2973967086215136],[103.19867552323444,0.29419900672501553],[103.19721348674382,0.29253160277009604],[103.1988010623285,0.2911235116193555],[103.19822093664231,0.2904547319032635],[103.20001659959904,0.2889549230512368]]]]},"properties":{"Id":0,"Persil":"29-10","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '08-01', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.31989253619159, 0.28922871008969586, 103.3249783843844, 0.29691473962690573,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.32285041469827,0.2912981458116153],[103.32336501722327,0.29253329935823724],[103.32402927713343,0.2943372379124998],[103.3249783843844,0.29691473962690573],[103.32386262967967,0.2956312079341067],[103.32202198955332,0.2935137886735268],[103.31989253619159,0.2910491991518455],[103.32179611713357,0.2893822651441768],[103.32198822308537,0.28922871008969586],[103.32285041469827,0.2912981458116153]]]]},"properties":{"Id":0,"Persil":"08-01","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '15-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.27858224032211, 0.28767541394974083, 103.28454692565946, 0.2946269963180581,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.28454692565946,0.2913705879183897],[103.28282187020527,0.2928102771781187],[103.28312603007909,0.29319315461162676],[103.28140213305083,0.2946269963180581],[103.2809036429013,0.29405240672679334],[103.2786569357258,0.2907810155364866],[103.27858224032211,0.2906945638005381],[103.27866843376388,0.29062248896512904],[103.28108548317178,0.28794487628735255],[103.28145989159624,0.28767541394974083],[103.28170730122281,0.2879841294102394],[103.28454692565946,0.2913705879183897]]]]},"properties":{"Id":0,"Persil":"15-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '18-05', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.26230493234999, 0.2918427456473325, 103.27001503333675, 0.29959733819071666,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.27001503333675,0.29831601436364236],[103.26854475451222,0.29959733819071666],[103.26838336943266,0.2995835639439129],[103.26437303741942,0.29497023302732645],[103.26230493234999,0.2925597874191365],[103.26312902672653,0.2918427456473325],[103.26413472849708,0.2931566359488179],[103.26505560495232,0.29372503828575386],[103.26594681941441,0.2939943528324876],[103.26679515942354,0.2948755862308687],[103.2688630089553,0.29401454805349386],[103.26937392848872,0.29445727238749875],[103.26970715050868,0.2948399534373013],[103.26820396186721,0.29618231831125774],[103.27001503333675,0.29831601436364236]]]]},"properties":{"Id":0,"Persil":"18-05","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '30-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1920841531786, 0.29055831634104373, 103.2003914998661, 0.3004161184119561,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1998248091199,0.29888977752826107],[103.19809701865948,0.3004161184119561],[103.1962461970839,0.2982682426238989],[103.19463620955986,0.29640376102836347],[103.1933004600448,0.29485076075018196],[103.1920841531786,0.2934929970827667],[103.19546134928706,0.29055831634104373],[103.19672796158763,0.29197787801784053],[103.19867552323444,0.29419900672501553],[103.2003914998661,0.29612984394235337],[103.1986342062524,0.2975755158395919],[103.1998248091199,0.29888977752826107]]]]},"properties":{"Id":0,"Persil":"30-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-04', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.27333253188758, 0.29621006042869047, 103.28065561712353, 0.3005930879268079,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.27515155715582,0.29749805270060053],[103.27670788556019,0.29621006042869047],[103.27770596547413,0.2970715828809878],[103.28057936027247,0.3005020469179791],[103.28065561712353,0.3005930879268079],[103.27438431538596,0.30009574496959424],[103.27427164301102,0.300086128392826],[103.27415058014017,0.2999429178392483],[103.27333253188758,0.29900344574195337],[103.27515155715582,0.29749805270060053]]]]},"properties":{"Id":0,"Persil":"17-04","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '16-04', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.27770596547413, 0.29405240672679334, 103.28414406733135, 0.30060573502991506,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.28414406733135,0.29778751869737013],[103.28081509251827,0.30060573502991506],[103.28065561712353,0.3005930879268079],[103.27770596547413,0.29707158288097096],[103.2809036429013,0.29405240672679334],[103.2826061933083,0.29601486935937066],[103.28414406733135,0.29778751869737013]]]]},"properties":{"Id":0,"Persil":"16-04","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-08', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, FALSE, TRUE,
  NULL, NULL, NULL, NULL,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[]},"properties":{"Id":0,"Persil":"17-08","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '24-14', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18902967092289, 0.24564614280273864, 103.19796414622377, 0.2551413161143239,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19249062181783,0.24564614280273864],[103.19796414622377,0.2522011827758429],[103.19457384107665,0.2551413161143239],[103.18902967092289,0.24860880100763671],[103.18926187223174,0.24840623465388173],[103.19249062181783,0.24564614280273864]]]]},"properties":{"Id":0,"Persil":"24-14","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '13-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2493939948511, 0.2412683834444597, 103.25892472161655, 0.25075149492909893,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25892472161655,0.2479137710350109],[103.25869278987477,0.24787132515755214],[103.25536359919286,0.25073579001176854],[103.25534560017005,0.25075149492909893],[103.25096243497609,0.2455647715581205],[103.2493939948511,0.24370855373941297],[103.25219984032786,0.2412683834444597],[103.25329969736043,0.241465757412819],[103.25892472161655,0.2479137710350109]]]]},"properties":{"Id":0,"Persil":"13-10","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '11-08', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.26761815033389, 0.24974577150231853, 103.2748878113108, 0.2568664258383706,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2748878113108,0.2542673688640102],[103.27196355317973,0.2568664258383706],[103.26761815033389,0.2519481128274619],[103.26992691159711,0.2499272853638668],[103.27013428781865,0.24974577150231853],[103.27162319513866,0.2511620327028565],[103.2748878113108,0.2542673688640102]]]]},"properties":{"Id":0,"Persil":"11-08","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '11-09', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.26174124024763, 0.24406567635982337, 103.27013428781865, 0.2519481128274619,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.26318027734058,0.24406567635982337],[103.26468158903577,0.24455913247976535],[103.26835167136943,0.24805013386060232],[103.26835858111487,0.24805670645580943],[103.27013428781865,0.24974577150231853],[103.26992691159711,0.2499272853638668],[103.26761815033389,0.2519481128274619],[103.26174124024763,0.24529640702612932],[103.26318027734058,0.24406567635982337]]]]},"properties":{"Id":0,"Persil":"11-09","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '12-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25329969736043, 0.241465757412819, 103.26318027734058, 0.24777645233656675,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25745087869203,0.24199364089917175],[103.26041204558358,0.2431558053490345],[103.26318027734058,0.24406567635982337],[103.26174124024763,0.24529640702612932],[103.25880511017013,0.24777645233656675],[103.25329969736043,0.241465757412819],[103.25399306722254,0.2415901855621534],[103.25576767744666,0.24190864645981863],[103.25745087869203,0.24199364089917175]]]]},"properties":{"Id":0,"Persil":"12-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '13-08', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.26123542134417, 0.2545203691575318, 103.2690417115497, 0.2638141114254845,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2690417115497,0.2594633261527487],[103.268423406985,0.26001286722434214],[103.2658255342734,0.2622956876092148],[103.26409754822556,0.2638141114254845],[103.26382653829312,0.26352349392077695],[103.26435578478099,0.26317175427791684],[103.26489772888536,0.2627220086582295],[103.26468868825651,0.2619467551452313],[103.26466909898903,0.26177093698643233],[103.26465114350935,0.26160978257253065],[103.2645798535303,0.2615350017881119],[103.26450262556133,0.26143330267524106],[103.26448778735816,0.2613166580803081],[103.26428579996704,0.2610982991121041],[103.26386684874745,0.2607513953937553],[103.26323517911118,0.25991422215029564],[103.26123542134417,0.25753480094594977],[103.26467938198113,0.2545203691575318],[103.2690417115497,0.2594633261527487]]]]},"properties":{"Id":0,"Persil":"13-08","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '10-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.29497486156016, 0.27323328148068593, 103.30434815435146, 0.2830522072680094,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.30434815435146,0.2801311634037386],[103.30094617088962,0.2830522072680094],[103.29934114846684,0.2811942796820437],[103.29676318570581,0.27821011032651827],[103.29510706656274,0.27628437865897965],[103.29497486156016,0.27612768349140776],[103.29657593112816,0.2747035812753533],[103.29832362639104,0.27323328148068593],[103.2984173551521,0.2733358331720022],[103.30434815435146,0.2801311634037386]]]]},"properties":{"Id":0,"Persil":"10-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '09-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.29832362639104, 0.27023932170770815, 103.30767356594119, 0.2801311634037386,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.30767356594119,0.2771780899779798],[103.30435299575595,0.28012700642214444],[103.30434815435146,0.2801311634037386],[103.2984173551521,0.2733358331720022],[103.29832362639104,0.27323328148068593],[103.30143171386823,0.27061850476771],[103.30185051142468,0.27023932170770815],[103.3019793965277,0.27039413103172527],[103.30767356594119,0.2771780899779798]]]]},"properties":{"Id":0,"Persil":"09-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '08-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.30185051142468, 0.2671041273762185, 103.3111970202042, 0.2771780899779798,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.30789795017243,0.27716065984173544],[103.30780839176236,0.277058354250915],[103.30767356594119,0.2771780899779798],[103.3019793965277,0.27039413103172527],[103.30185051142468,0.27023932170770815],[103.3052755747839,0.2671041273762185],[103.30667447729247,0.2690999246285056],[103.30697389168981,0.26948758723157096],[103.3111970202042,0.2743546023185755],[103.31109086803525,0.27444834117887756],[103.3084281226124,0.2767729707144577],[103.30789795017243,0.27716065984173544]]]]},"properties":{"Id":0,"Persil":"08-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '07-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.30560936798052, 0.2647918185926937, 103.31453303265641, 0.2743546023185755,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.30883999017797,0.2647918185926937],[103.31141293838041,0.26780475785124774],[103.31453303265641,0.27139957697037337],[103.31284178836253,0.2729021699222252],[103.3111970202042,0.2743546023185755],[103.30697389168981,0.26948758723157096],[103.30667447729247,0.2690999246285056],[103.30560936798052,0.26758034576119505],[103.30883999017797,0.2647918185926937]]]]},"properties":{"Id":0,"Persil":"07-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '06-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.30883999017797, 0.26188054897979784, 103.3178753417741, 0.27139957697037337,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.31221280186372,0.26188054897979784],[103.3178753417741,0.2684484037508757],[103.31691047414465,0.269287324310429],[103.31453303265641,0.27139957697037337],[103.31141293838041,0.26780475785124774],[103.30883999017797,0.2647918185926937],[103.31221280186372,0.26188054897979784]]]]},"properties":{"Id":0,"Persil":"06-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '05-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.31221280186371, 0.2589656692045388, 103.32124422751227, 0.2684484037508757,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.31558978317871,0.2589656692045388],[103.32124422751227,0.26551926156849587],[103.3178753417741,0.2684484037508757],[103.31221280186371,0.26188054897979784],[103.31558978317871,0.2589656692045388]]]]},"properties":{"Id":0,"Persil":"05-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '04-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.31558978317871, 0.2560806940537024, 103.32468812954995, 0.26551926156849587,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.31893210639474,0.2560806940537024],[103.31974076796355,0.2570311160175609],[103.32060220510436,0.25804216175440614],[103.32114313339748,0.2586376266920903],[103.32205684454729,0.25975802895066813],[103.32278330616408,0.26058972294736804],[103.32328947784214,0.2611604595081273],[103.3233628088676,0.26124124775142077],[103.32374436061309,0.26166160054480736],[103.32383050742807,0.2617393762364363],[103.32388100619018,0.26179321971928493],[103.3238809891053,0.26192182957987864],[103.3239285185185,0.26196370896021826],[103.32403843600369,0.2620175604553321],[103.32408002155884,0.2620743936767258],[103.32417210706859,0.2621760976179646],[103.32435625957844,0.26222088665509596],[103.32468812954995,0.26249224993125403],[103.32171622487076,0.2651088735368106],[103.32124422751227,0.26551926156849587],[103.31558978317871,0.2589656692045388],[103.31893210639474,0.2560806940537024]]]]},"properties":{"Id":0,"Persil":"04-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '07-05', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.29951977539359, 0.25727326864732797, 103.30883999017797, 0.26758034576119505,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.29951977539359,0.25982173789929713],[103.30241937503548,0.25727326864732797],[103.30883999017797,0.2647918185926937],[103.30560936798052,0.26758034576119505],[103.30529062976125,0.2671256061109824],[103.3058321742737,0.2666354256914288],[103.3019904052566,0.2626193499665252],[103.29951977539359,0.25982173789929713]]]]},"properties":{"Id":0,"Persil":"07-05","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '07-06', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.294136891438, 0.24922315445436583, 103.30241937503548, 0.25982173789929713,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.29760504773688,0.2576681517079426],[103.29451159191031,0.2542492552370735],[103.294136891438,0.25130626489412283],[103.29451674068417,0.2504417809102557],[103.29545524792249,0.24922315445436583],[103.296960513253,0.2508809702706673],[103.30241937503548,0.25727326864732797],[103.29951977539359,0.25982173789929713],[103.29814104286234,0.25826053607124483],[103.29760504773688,0.2576681517079426]]]]},"properties":{"Id":0,"Persil":"07-06","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '06-06', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.29545524792249, 0.24565619196134275, 103.30573108074552, 0.25727326864732797,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.30573108074552,0.2543625874350376],[103.30241937503548,0.25727326864732797],[103.296960513253,0.2508809702706673],[103.29545524792249,0.24922315445436583],[103.29739874844934,0.24669956519514608],[103.29820228306366,0.24565619196134275],[103.2994993026488,0.2471345717857176],[103.30573108074552,0.2543625874350376]]]]},"properties":{"Id":0,"Persil":"06-06","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '06-05', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.30241937503548, 0.2543625874350376, 103.31221280186372, 0.2647918185926937,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.30573108074552,0.2543625874350376],[103.31221280186372,0.26188054897979784],[103.30883999017797,0.2647918185926937],[103.30241937503548,0.25727326864732797],[103.30573108074552,0.2543625874350376]]]]},"properties":{"Id":0,"Persil":"06-05","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '05-05', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.30573108074552, 0.2514198696853695, 103.31558978317871, 0.26188054897979784,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.30907922416081,0.2514198696853695],[103.31558978317871,0.2589656692045388],[103.31221280186371,0.26188054897979784],[103.30573108074552,0.2543625874350376],[103.30907922416081,0.2514198696853695]]]]},"properties":{"Id":0,"Persil":"05-05","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '04-05', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.30907922416081, 0.24852369132818333, 103.31893210639474, 0.2589656692045388,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.31237440388873,0.24852369132818333],[103.31521044121195,0.2518610995272833],[103.31707353091589,0.2539765181211255],[103.31799105978463,0.2549823046596305],[103.31893210639474,0.2560806940537024],[103.31558978317871,0.2589656692045388],[103.30907922416081,0.2514198696853695],[103.31237440388873,0.24852369132818333]]]]},"properties":{"Id":0,"Persil":"04-05","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '04-06', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.30085812543197, 0.24220762526305856, 103.31237440388873, 0.2514198696853695,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.30841383870981,0.2438629703709927],[103.31237440388873,0.24852369132818333],[103.30907922416081,0.2514198696853695],[103.30216425944413,0.24340541186961462],[103.30085812543197,0.24220762526305856],[103.30285550111333,0.2424381322221102],[103.30513351982457,0.2427010266888856],[103.30841383870981,0.2438629703709927]]]]},"properties":{"Id":0,"Persil":"04-06","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '03-06', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.30841383870981, 0.2438629703709927, 103.31501367945216, 0.24852266157297456,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.31501367945216,0.2462007477567959],[103.31237352882994,0.24852266157297456],[103.30841383870981,0.2438629703709927],[103.31029239283599,0.24452838613479647],[103.31495292421036,0.24617922718038357],[103.31501367945216,0.2462007477567959]]]]},"properties":{"Id":0,"Persil":"03-06","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '03-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.31895936600222, 0.25343269247688305, 103.32791096212293, 0.26249224993125403,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.32212472997486,0.25343269247688305],[103.32671402666271,0.2582426296638391],[103.32766391799996,0.25934292232866457],[103.32791096212293,0.2596552524896175],[103.32754124377134,0.2599837389851228],[103.32600806335319,0.26131150745628134],[103.32468812954995,0.26249224993125403],[103.32435625957844,0.26222088665509596],[103.32417210706859,0.2621760976179646],[103.32408002155884,0.2620743936767258],[103.32403843600369,0.2620175604553321],[103.3239285185185,0.26196370896021826],[103.3238809891053,0.26192182957987864],[103.32388100619018,0.26179321971928493],[103.32383050742807,0.2617393762364363],[103.32374436061309,0.26166160054480736],[103.3233628088676,0.26124124775142077],[103.32328947784214,0.2611604595081273],[103.32278330616408,0.26058972294736804],[103.32205684454729,0.25975802895066813],[103.32114313339748,0.2586376266920903],[103.32060220510436,0.25804216175440614],[103.31974076796355,0.2570311160175609],[103.31895936600222,0.2561127323264464],[103.32212472997486,0.25343269247688305]]]]},"properties":{"Id":0,"Persil":"03-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '18-04', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.26854475451222, 0.29696883025372217, 103.27427164301102, 0.3000861283928428,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2687318777626,0.2994342634788474],[103.2715608819863,0.29696883025372217],[103.27333253188759,0.29900344574197024],[103.27415058014017,0.29994291783923144],[103.27427164301102,0.3000861283928428],[103.26854475451222,0.29959733819071666],[103.2687318777626,0.2994342634788474]]]]},"properties":{"Id":0,"Persil":"18-04","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-13', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17297237730618, 0.272715137837833, 103.18012863293131, 0.28058330476278454,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17297237730618,0.2738742118255334],[103.17430895664548,0.272715137837833],[103.17735350695044,0.276321894361254],[103.1797667973673,0.2791296929663375],[103.18012863293131,0.27955138501101606],[103.1789553373138,0.28058330476278454],[103.17619374613759,0.27751082790560466],[103.17486852421351,0.2760750065977074],[103.17297237730618,0.2738742118255334]]]]},"properties":{"Id":0,"Persil":"31-13","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-12', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1789553373138, 0.27955138501101606, 103.18614924652134, 0.28737530409215045,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1789553373138,0.28058330476278454],[103.18012863293131,0.27955138501101606],[103.18268489863391,0.2825305242706426],[103.18563329514193,0.28597089786274954],[103.18614924652134,0.2865725391811285],[103.18522379437937,0.28737530409215045],[103.18241477735815,0.2841268155215783],[103.17923623230386,0.28089582192409907],[103.1789553373138,0.28058330476278454]]]]},"properties":{"Id":0,"Persil":"31-12","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-11', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18522379437937, 0.2865725391811285, 103.1920841531786, 0.2941464526179742,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18522379437937,0.28737530409215045],[103.18614924652134,0.2865725391811285],[103.18969210319304,0.29070380709032584],[103.19183654631043,0.2932165936653867],[103.1920841531786,0.2934929970827667],[103.19133216232434,0.2941464526179742],[103.1884270127396,0.2910081184949339],[103.18541715246641,0.2875989134496832],[103.18522379437937,0.28737530409215045]]]]},"properties":{"Id":0,"Persil":"31-11","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19133216232434, 0.2934929970827667, 103.19809701865948, 0.3009627947290231,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19809701865948,0.3004161184119561],[103.19747818998567,0.3009627947290231],[103.19466897984113,0.29792700319228366],[103.19147733823588,0.29430328142874795],[103.19133216232434,0.2941464526179742],[103.1920841531786,0.2934929970827667],[103.1933004600448,0.29485076075018196],[103.19463620955986,0.29640376102836347],[103.1962461970839,0.2982682426238989],[103.19809701865948,0.3004161184119561]]]]},"properties":{"Id":0,"Persil":"31-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '02-05', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.31533211742385, 0.24631354410010675, 103.32643872328111, 0.25343269247688305,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.3257761397815,0.2503411173475494],[103.32212472997486,0.25343269247688305],[103.31533211742385,0.24631354410010675],[103.31961346656934,0.2478300745346193],[103.32238238037831,0.24858173780349288],[103.32484921968613,0.249251398811819],[103.32601589645913,0.2495681110782941],[103.32643872328111,0.24977728070809813],[103.3257761397815,0.2503411173475494]]]]},"properties":{"Id":0,"Persil":"02-05","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', 'BELUM-BERKODE-0145', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, FALSE, TRUE,
  NULL, NULL, NULL, NULL,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[]},"properties":{"Id":0,"Persil":null,"Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '27-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.202194220728, 0.28326343692186884, 103.20992802704151, 0.29157136336099404,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20992802704151,0.2900805092098351],[103.2082089408353,0.29157136336099404],[103.2071465137832,0.2903705315614923],[103.20496066786467,0.2878656588790645],[103.202194220728,0.28470761962798513],[103.2039074634853,0.28326343692186884],[103.20992802704151,0.2900805092098351]]]]},"properties":{"Id":0,"Persil":"27-10","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '25-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21072337033314, 0.27588377381419055, 103.218258074953, 0.2840908918870916,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.21072337033314,0.2773256175396835],[103.21236592865893,0.27588377381419055],[103.21710236778789,0.28141566455932737],[103.218258074953,0.2827511103643025],[103.21820321285794,0.2827979505329219],[103.21674899576145,0.2840908918870916],[103.21072337033314,0.2773256175396835]]]]},"properties":{"Id":0,"Persil":"25-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '28-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19885244818813, 0.28470761962798513, 103.20256213734774, 0.2889549230512368,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20256213734774,0.2851276145523834],[103.20077989521538,0.286677611449422],[103.20158067661721,0.2876004695365669],[103.20001659959902,0.2889549230512368],[103.19973139331027,0.2886279013366079],[103.19921885290452,0.28803523046759905],[103.19885244818813,0.2876115422984378],[103.2004133344625,0.28625516987210964],[103.202194220728,0.28470761962798513],[103.20256213734774,0.2851276145523834]]]]},"properties":{"Id":0,"Persil":"28-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '28-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 2,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20001659959902, 0.2876004695365669, 103.20640091971889, 0.29451947503583953,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20158067661721,0.2876004695365669],[103.20640091971889,0.2931555595171099],[103.20484492995179,0.29451947503583953],[103.20054008261562,0.28955515659734815],[103.20001659959902,0.2889549230512368],[103.20158067661721,0.2876004695365669]]]]},"properties":{"Id":0,"Persil":"28-10","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '29-10', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19546134928706, 0.2876115422984378, 103.20001659959904, 0.29253160277009604,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20001659959904,0.2889549230512368],[103.19822093664231,0.2904547319032635],[103.1988010623285,0.2911235116193555],[103.19721348674382,0.29253160277009604],[103.19672796158763,0.29197787801784053],[103.19546134928706,0.29055831634104373],[103.19885244818813,0.2876115422984378],[103.19973139331027,0.2886279013366079],[103.20001659959904,0.2889549230512368]]]]},"properties":{"Id":0,"Persil":"29-10","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '30-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1986342062524, 0.29612984394235337, 103.20151738826713, 0.29888977752826107,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2003914998661,0.29612984394235337],[103.20151738826713,0.2973967086215136],[103.20140282406977,0.29749574640216436],[103.1998248091199,0.29888977752826107],[103.1986342062524,0.2975755158395919],[103.2003914998661,0.29612984394235337]]]]},"properties":{"Id":0,"Persil":"30-10","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', 'Rawa', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2708471994457, 0.29344983099527505, 103.27459160549233, 0.29696883025372217,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2708471994457,0.29614921692675467],[103.27393373326194,0.29344983099527505],[103.27459160549233,0.29429309167448736],[103.2715608819863,0.29696883025372217],[103.2708471994457,0.29614921692675467]]]]},"properties":{"Id":0,"Persil":"Rawa","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-07', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2553565747689, 0.27691681412916247, 103.25885530749217, 0.2806461475867682,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25642014498366,0.27691681412916247],[103.25885530749217,0.27980791071281097],[103.25784492756394,0.2806461475867682],[103.25547923361782,0.2779849471345909],[103.2553565747689,0.2778441316840236],[103.25642014498366,0.27691681412916247]]]]},"properties":{"Id":0,"Persil":"17-07","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '11-04', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.29606907888761, 0.2811942796820605, 103.30094617088962, 0.2859759862329062,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.29934114846682,0.2811942796820605],[103.30094617088962,0.2830522072680262],[103.30090300779992,0.2830892683032056],[103.29766214561894,0.2859302994165049],[103.29760961714868,0.2859759862329062],[103.29606907888761,0.2842070031165019],[103.29934114846682,0.2811942796820605]]]]},"properties":{"Id":0,"Persil":"11-04","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '12-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2927325573236, 0.2842070031165019, 103.29716726147505, 0.2888994190461206,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.29589794492512,0.2874647174624314],[103.29434166554067,0.2888182927970614],[103.29425026410364,0.2888994190461206],[103.2927325573236,0.28714478736596205],[103.2931960204147,0.28672791867922937],[103.29493695394044,0.2851966887824049],[103.29606907888761,0.2842070031165019],[103.29716726147505,0.28546803382719904],[103.29543728639527,0.2869404349612972],[103.29589794492512,0.2874647174624314]]]]},"properties":{"Id":0,"Persil":"12-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '13-04', '0', 'Belum Ditanam Ulang', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.29100147864912, 0.28714478736596205, 103.29425026410364, 0.2904250516107789,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.29100147864912,0.2886680505303008],[103.29198040588423,0.28782132053652504],[103.2927325573236,0.28714478736596205],[103.29425026410364,0.2888994190461206],[103.29253139801088,0.2904250516107789],[103.29100147864912,0.2886680505303008]]]]},"properties":{"Id":0,"Persil":"13-04","Keterangan":"Belum Ditanam Ulang","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '12-04', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 2,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.29543728639527, 0.28546803382719904, 103.29760961714868, 0.2874647174624314,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.29716726147505,0.28546803382719904],[103.29760961714868,0.2859759862329062],[103.29589794492512,0.2874647174624314],[103.29543728639527,0.2869404349612972],[103.29716726147505,0.28546803382719904]]]]},"properties":{"Id":0,"Persil":"12-04","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '13-04', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 2,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.28933608649544, 0.2886680505303008, 103.29253139801088, 0.2918984180838883,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.29253139801088,0.2904250516107789],[103.29093016928428,0.2918462687012214],[103.29087048821378,0.2918984180838883],[103.29008274678252,0.29096171853357133],[103.28933608649544,0.2901085409591111],[103.29100147864912,0.2886680505303008],[103.29253139801088,0.2904250516107789]]]]},"properties":{"Id":0,"Persil":"13-04","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '14-04', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.28594827589221, 0.2901085409591111, 103.29087048821378, 0.2948410454738111,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.28933608649544,0.2901085409591111],[103.29008274678252,0.29096171853357133],[103.29087048821378,0.2918984180838883],[103.28755253941779,0.2947976394845682],[103.28750309103695,0.2948410454738111],[103.28594827589221,0.2930418033791303],[103.28933608649544,0.2901085409591111]]]]},"properties":{"Id":0,"Persil":"14-04","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '15-04', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.28140213305083, 0.2913705879183897, 103.28670915890399, 0.29778751869737013,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.28454692565946,0.2913705879183897],[103.28594827589221,0.2930418033791303],[103.28670915890399,0.29392230177216927],[103.28497001458318,0.29541385838626566],[103.28577149269013,0.2963610479196248],[103.28421085052483,0.29773098181483476],[103.2841440673314,0.29778751869737013],[103.2826061933083,0.29601486935937066],[103.28140213305083,0.2946269963180581],[103.28312603007909,0.29319315461162676],[103.28282187020527,0.2928102771781187],[103.28454692565946,0.2913705879183897]]]]},"properties":{"Id":0,"Persil":"15-04","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '15-04', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 2,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.28497001458315, 0.2939223017721525, 103.28750309103695, 0.2963610479196248,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.28670915890399,0.2939223017721525],[103.28750309103695,0.2948410454738111],[103.28577149269013,0.2963610479196248],[103.28497001458315,0.29541385838624884],[103.28670915890399,0.2939223017721525]]]]},"properties":{"Id":0,"Persil":"15-04","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-04', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2715608819863, 0.29540041105402043, 103.27515155715582, 0.29900344574195337,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.27515155715582,0.29749805270060053],[103.27333253188758,0.29900344574195337],[103.2715608819863,0.296968830253739],[103.27333738158467,0.29540041105402043],[103.27515155715582,0.29749805270060053]]]]},"properties":{"Id":0,"Persil":"17-04","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '18-05', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.26820396186721, 0.2948399534373013, 103.2715608819863, 0.29831601436364236,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.26970715050868,0.2948399534373013],[103.2715608819863,0.29696883025372217],[103.27001503333675,0.29831601436364236],[103.26820396186721,0.29618231831125774],[103.26970715050868,0.2948399534373013]]]]},"properties":{"Id":0,"Persil":"18-05","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '18-06', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25667534293973, 0.2845777704401574, 103.25991916231263, 0.28784032163103673,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25836317645002,0.2845777704401574],[103.25991916231263,0.28638294518233715],[103.2582229286198,0.28784032163103673],[103.25667534293973,0.28603852183313133],[103.25836317645002,0.2845777704401574]]]]},"properties":{"Id":0,"Persil":"18-06","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-07', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25399873954719, 0.2753388851628552, 103.25642014498366, 0.2778441316840236,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25642014498366,0.27691681412916247],[103.2553565747689,0.2778441316840236],[103.25399873954719,0.2762853037317091],[103.25509105734525,0.2753388851628552],[103.25642014498366,0.27691681412916247]]]]},"properties":{"Id":0,"Persil":"17-07","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-08', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 2,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.24788129466735, 0.2663501976745894, 103.25367137728448, 0.2721973389792143,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25367137728448,0.2692987701556814],[103.25047197555217,0.2721973389792143],[103.25041788541948,0.27213506678659294],[103.25007125484646,0.27173600247461815],[103.24905266003442,0.270563328743944],[103.24788129466735,0.2692232936250841],[103.24941177545577,0.26788371601149963],[103.25116383206164,0.2663501976745894],[103.25289376663297,0.2683811950579416],[103.25367137728448,0.2692987701556814]]]]},"properties":{"Id":0,"Persil":"17-08","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-08', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 3,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25229905587221, 0.2714706288672157, 103.25722399209684, 0.2762853037317091,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25551194406354,0.2714706288672157],[103.25722399209684,0.2734908397655755],[103.25399873954719,0.2762853037317091],[103.25229905587221,0.2743046998794162],[103.25551194406354,0.2714706288672157]]]]},"properties":{"Id":0,"Persil":"17-08","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-08', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 4,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25206679001762, 0.2692987701556814, 103.25551194406354, 0.2727727138137225,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25206679001762,0.27075248291549636],[103.25367137728448,0.2692987701556814],[103.2540180735717,0.26970786956705906],[103.25551194406354,0.2714706288672157],[103.2540358169618,0.2727727138137225],[103.25206679001762,0.27075248291549636]]]]},"properties":{"Id":0,"Persil":"17-08","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '18-07', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25245295866497, 0.27628530373169236, 103.26003767100312, 0.2845777704401574,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25245295866497,0.27762078712261573],[103.25310704762623,0.27706585715121473],[103.25398414895197,0.2762979454750081],[103.25399873954719,0.27628530373169236],[103.25547923361782,0.27798494713460775],[103.26003767100312,0.2831127989636481],[103.26001588827182,0.2831474126221971],[103.25836317645002,0.2845777704401574],[103.25245295866497,0.27762078712261573]]]]},"properties":{"Id":0,"Persil":"18-07","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '18-07', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 2,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.25071131383237, 0.2776207871226326, 103.25522098635791, 0.28239352744719176,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25522098635791,0.28087905833896887],[103.2535450500684,0.28239352744719176],[103.25071131383237,0.27911795684599644],[103.2523955445873,0.27766949728472295],[103.25245295866497,0.2776207871226326],[103.25522098635791,0.28087905833896887]]]]},"properties":{"Id":0,"Persil":"18-07","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '16-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.24529579802406, 0.2565377351909032, 103.24909760129063, 0.2600204175244482,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.24909760129063,0.2570579365902872],[103.24576381861698,0.2600204175244482],[103.24535209168944,0.2595406886510416],[103.24529579802406,0.2594732577635765],[103.24865585095844,0.2565377351909032],[103.24868629223262,0.25657327469817376],[103.24909760129063,0.2570579365902872]]]]},"properties":{"Id":0,"Persil":"16-09","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '15-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.24865585095844, 0.25363643528474517, 103.25312148815145, 0.25788182028884826,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.25312148815145,0.25487355633102554],[103.24979775666625,0.25788182028884826],[103.24971284220945,0.25778289991951425],[103.24868629223262,0.25657327469817376],[103.24865585095844,0.2565377351909032],[103.25205381317639,0.25363643528474517],[103.25312148815145,0.25487355633102554]]]]},"properties":{"Id":0,"Persil":"15-09","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '17-05', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2708471994457, 0.29344983099530875, 103.27459160549236, 0.296968830253739,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2715608819863,0.296968830253739],[103.2708471994457,0.29614921692675467],[103.27393373326194,0.29344983099530875],[103.27459160549236,0.29429309167448736],[103.27333738158467,0.29540041105402043],[103.2715608819863,0.296968830253739]]]]},"properties":{"Id":0,"Persil":"17-05","Keterangan":"Sudah Ditanam","HGU":null,"layer":"Data_Tanam_HGU_01","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_01.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '32-13', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17081165394538, 0.27954649115577507, 103.17702759079465, 0.28557800279113793,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17452951686255,0.27954649115577507],[103.17702759079465,0.282391176236443],[103.17335833068685,0.28557800279113793],[103.17081165394538,0.2827042003014334],[103.17452951686255,0.27954649115577507]]]]},"properties":{"Id":0,"Persil":"32-13","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '33-13', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16559556475715, 0.2803797065305983, 103.17335833068684, 0.2883486126505529,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17335833068684,0.28557800279111356],[103.17016828056488,0.2883486126505529],[103.16559556475715,0.28307581204225835],[103.16564539781211,0.28302034983407937],[103.16875175324084,0.2803797065305983],[103.17335833068684,0.28557800279111356]]]]},"properties":{"Id":0,"Persil":"33-13","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-12', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17702759079465, 0.2808217847801982, 103.18489702682285, 0.28933728011922233,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18489702682285,0.2875947864608193],[103.18289073971435,0.28933728011922233],[103.17702759079465,0.2823911762364262],[103.17883455686196,0.2808217847801982],[103.17915938358092,0.28118924968874864],[103.18489702682285,0.2875947864608193]]]]},"properties":{"Id":0,"Persil":"31-12","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '34-13', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16260738452159, 0.28307581204225835, 103.17016828056488, 0.2912825562474634,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17016828056488,0.2883486126505529],[103.16679015822612,0.2912825562474634],[103.16260738452159,0.28640153208829267],[103.16559556475715,0.28307581204225835],[103.17016828056488,0.2883486126505529]]]]},"properties":{"Id":0,"Persil":"34-13","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '32-12', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17335833068684, 0.2823911762364262, 103.18286829049838, 0.29242869065757937,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18286829049838,0.2893106843315888],[103.17922901123835,0.29242869065757937],[103.17335833068684,0.28557800279113793],[103.17702759079465,0.2823911762364262],[103.18286829049838,0.2893106843315888]]]]},"properties":{"Id":0,"Persil":"32-12","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '35-13', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16056353702426, 0.28795575564948417, 103.16679015822609, 0.2943653145368522,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16393927202063,0.28795575564948417],[103.16679015822609,0.2912825562474562],[103.16324067473514,0.2943653145368522],[103.16093249033796,0.29154218186340636],[103.16076583569868,0.2913383474059107],[103.16056353702426,0.2910909169573903],[103.16393927202063,0.28795575564948417]]]]},"properties":{"Id":0,"Persil":"35-13","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '33-12', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17016828056488, 0.28557800279111356, 103.17927266283802, 0.2952860950577702,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17927266283802,0.2924796292821033],[103.17604130626972,0.2952860950577702],[103.17016828056488,0.2883486126505529],[103.17335833068684,0.28557800279111356],[103.17927266283802,0.2924796292821033]]]]},"properties":{"Id":0,"Persil":"33-12","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-11', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18289073971435, 0.2875947864608193, 103.1906788743309, 0.2962834271758839,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1906788743309,0.29461155683686346],[103.18875388839763,0.2962834271758839],[103.18289073971435,0.28933728011922233],[103.18489702682285,0.2875947864608193],[103.18520225064512,0.28793554102862357],[103.1906788743309,0.29461155683686346]]]]},"properties":{"Id":0,"Persil":"31-11","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '34-12', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16679015822612, 0.2883486126505529, 103.17604130626972, 0.2982900382029386,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17604130626972,0.2952860950577702],[103.17258256053236,0.2982900382029386],[103.16679015822612,0.2912825562474634],[103.17016828056488,0.2883486126505529],[103.17604130626972,0.2952860950577702]]]]},"properties":{"Id":0,"Persil":"34-12","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '32-11', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17930306346229, 0.28935343577190786, 103.18875388839763, 0.2993568892364394,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18290437652355,0.28935343577190786],[103.18875388839763,0.2962834271758839],[103.18521510164481,0.2993568892364394],[103.17930306346229,0.29251481220607944],[103.18290437652355,0.28935343577190786]]]]},"properties":{"Id":0,"Persil":"32-11","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '37-13', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15298681035848, 0.2930210740193381, 103.1599107515675, 0.300502817402957,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15786440686533,0.29481278880234274],[103.1599107515675,0.29725737022627347],[103.15617391675065,0.300502817402957],[103.15430789984654,0.29829027205850867],[103.15298681035848,0.296723852449279],[103.15313417243276,0.29656833670727345],[103.15633793712806,0.2930493965394573],[103.15636457013667,0.2930210740193381],[103.15786440686533,0.29481278880234274]]]]},"properties":{"Id":0,"Persil":"37-13","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '35-12', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1632406747351, 0.2912825562474634, 103.17258256053236, 0.3012988289756557,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17258256053236,0.2982900382029386],[103.16911821697961,0.3012988289756557],[103.1632406747351,0.2943653145368563],[103.16679015822612,0.2912825562474634],[103.17258256053236,0.2982900382029386]]]]},"properties":{"Id":0,"Persil":"35-12","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '33-11', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17604130626972, 0.2924796292821033, 103.1852151016448, 0.30218776335706443,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1852151016448,0.2993568892364437],[103.18195561799128,0.30218776335706443],[103.17604130626972,0.2952860950577702],[103.17927266283802,0.2924796292821033],[103.1852151016448,0.2993568892364437]]]]},"properties":{"Id":0,"Persil":"33-11","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '38-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1502648457894, 0.29672385244927896, 103.15617391675065, 0.3030583279244388,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15430789984654,0.29829027205850867],[103.15617391675065,0.300502817402957],[103.15323146822932,0.3030583279244388],[103.15149906034726,0.301036688591296],[103.1502648457894,0.29959641989513747],[103.15298681035848,0.29672385244927896],[103.15430789984654,0.29829027205850867]]]]},"properties":{"Id":0,"Persil":"38-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18875388839763, 0.2949047548722654, 103.19453220004615, 0.30119314381698187,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19453220004615,0.2997515139525821],[103.19289809254849,0.30119314381698187],[103.18875388839763,0.2962834271758839],[103.19034128742022,0.2949047548722654],[103.19453220004615,0.2997515139525821]]]]},"properties":{"Id":0,"Persil":"31-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '29-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20162600281787, 0.2956991962779671, 103.21149582703099, 0.30501439814528297,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2061083695169,0.2956991962779671],[103.20784870689049,0.29766750133181014],[103.21074179516822,0.3012726462807062],[103.21149582703099,0.30221226487894665],[103.20816336120751,0.30501439814528297],[103.20742927548146,0.3041626148631471],[103.20162600281787,0.29742891263989585],[103.20327802749347,0.2960459982643041],[103.20431328168738,0.2972456551633426],[103.2061083695169,0.2956991962779671]]]]},"properties":{"Id":0,"Persil":"29-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '36-12', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16150667821297, 0.2962297399115779, 103.16911821697961, 0.3042449130585305,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16482115222107,0.2962297399115779],[103.16911821697961,0.3012988289756523],[103.16572606060936,0.3042449130585305],[103.16150667821297,0.29916815718146766],[103.16482115222107,0.2962297399115779]]]]},"properties":{"Id":0,"Persil":"36-12","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '34-11', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17258256053236, 0.2952860950577702, 103.18195561799128, 0.30525370946646696,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18195561799128,0.30218776335706443],[103.17842545423264,0.30525370946646696],[103.17258256053236,0.2982900382029386],[103.17604130626972,0.2952860950577702],[103.18195561799128,0.30218776335706443]]]]},"properties":{"Id":0,"Persil":"34-11","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '39-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14705319172971, 0.2995964198950712, 103.15323146822931, 0.30621782756452154,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15323146822931,0.30305832792446125],[103.14959356317534,0.30621782756452154],[103.14705319172971,0.3032167714013197],[103.15017106370716,0.299695390328383],[103.1502648457894,0.2995964198950712],[103.15323146822931,0.30305832792446125]]]]},"properties":{"Id":0,"Persil":"39-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '32-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1852151016448, 0.2962834271758899, 103.19482940133938, 0.3064814696126695,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19482940133938,0.30346189613918434],[103.19140752247571,0.3064814696126695],[103.1911283165244,0.30622876345006406],[103.1852151016448,0.2993568892364437],[103.18875388839763,0.2962834271758899],[103.19458369020624,0.3031901090610251],[103.19482940133938,0.30346189613918434]]]]},"properties":{"Id":0,"Persil":"32-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '30-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19839253363044, 0.297428912639879, 103.20816336120751, 0.30806504986312866,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20742927548142,0.30416261486313034],[103.20816336120751,0.3050143981452661],[103.2046362874776,0.30806504986312866],[103.20394227151131,0.30720479744781315],[103.19839253363044,0.30032575277274204],[103.20162600281785,0.297428912639879],[103.20742927548142,0.30416261486313034]]]]},"properties":{"Id":0,"Persil":"30-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '37-12', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15617391675065, 0.2972534194239837, 103.16572606060936, 0.3074044368229605,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16572606060936,0.30424491305850243],[103.16208813282236,0.3074044368229605],[103.15617391675065,0.30050281740296864],[103.15991530054335,0.2972534194239837],[103.16572606060936,0.30424491305850243]]]]},"properties":{"Id":0,"Persil":"37-12","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '35-11', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16911821697961, 0.2982900382029386, 103.17842545423264, 0.30823238628682226,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17842545423264,0.30525370946646696],[103.17499576007582,0.30823238628682226],[103.16911821697961,0.3012988289756557],[103.17258256053236,0.2982900382029386],[103.17842545423264,0.30525370946646696]]]]},"properties":{"Id":0,"Persil":"35-11","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '40-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1449843042296, 0.30464701877381817, 103.14959356317536, 0.30924356515633694,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.14826388620736,0.30464701877381817],[103.14959356317536,0.3062178275645339],[103.14610965891063,0.30924356515633694],[103.14594740549657,0.3090542213810778],[103.1449843042296,0.30788943403167823],[103.14826388620736,0.30464701877381817]]]]},"properties":{"Id":0,"Persil":"40-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '33-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18195561799128, 0.2993568892364394, 103.19140752247576, 0.3093994211891205,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19112831652441,0.3062287634501012],[103.19140752247576,0.3064814696126957],[103.19021639858474,0.30750280393719187],[103.18800447757741,0.3093994211891205],[103.18771894676166,0.30908037350968254],[103.18195561799128,0.3021877633570905],[103.18405367694615,0.3003655923751254],[103.18521510164481,0.2993568892364394],[103.19112831652441,0.3062287634501012]]]]},"properties":{"Id":0,"Persil":"33-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '38-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15323146822931, 0.30050281740296864, 103.16208813282236, 0.31002801952581416,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16208813282236,0.3074044368229602],[103.15906728261848,0.31002801952581416],[103.15323146822931,0.30305832792446125],[103.15617391675065,0.30050281740296864],[103.16208813282236,0.3074044368229602]]]]},"properties":{"Id":0,"Persil":"38-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19482940133938, 0.30032575277274204, 103.2046362874776, 0.3108592158116131,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20394227151131,0.30720479744781315],[103.2046362874776,0.30806504986312866],[103.20120245615001,0.3108592158116131],[103.20109778455743,0.31079225565072716],[103.20050609151437,0.31020262661075965],[103.20047966837183,0.3101762956466176],[103.19482940133938,0.3034618961391767],[103.19839253363044,0.30032575277274204],[103.20394227151131,0.30720479744781315]]]]},"properties":{"Id":0,"Persil":"31-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '36-11', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16572606060936, 0.3027444261391349, 103.17345603058453, 0.31114657672764673,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17345603058453,0.30956963156575645],[103.17164030230514,0.31114657672764673],[103.16572606060936,0.3042449130585305],[103.16745374094948,0.3027444261391349],[103.17345603058453,0.30956963156575645]]]]},"properties":{"Id":0,"Persil":"36-11","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '34-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17842545423264, 0.30218776335706443, 103.18800447757741, 0.31238134531758854,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18800447757741,0.30939942118910974],[103.18440963160097,0.31238134531758854],[103.18423012049828,0.3121718625739954],[103.17842545423264,0.30525370946646696],[103.18195561799128,0.30218776335706443],[103.18771894676166,0.3090803735096621],[103.18800447757741,0.30939942118910974]]]]},"properties":{"Id":0,"Persil":"34-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '41-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14043324335829, 0.30655683696709635, 103.1461096589106, 0.31240502784643265,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1461096589106,0.3092435651563149],[103.1424694612169,0.31240502784643265],[103.14043324335829,0.310028829313796],[103.14378754204691,0.3066565378888694],[103.14388244872,0.30655683696709635],[103.14594740549656,0.3090542213810773],[103.1461096589106,0.3092435651563149]]]]},"properties":{"Id":0,"Persil":"41-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '39-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15099533459102, 0.30459839864033317, 103.15906728261848, 0.31311944400860875,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15452099279001,0.30459839864033317],[103.15906728261848,0.3100280195258151],[103.1555077341337,0.31311944400860875],[103.15099533459102,0.3078536386207027],[103.15452099279001,0.30459839864033317]]]]},"properties":{"Id":0,"Persil":"39-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '32-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19140752247571, 0.30346189613918434, 103.20050609151437, 0.31323029971040073,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20050609151437,0.3102026266107393],[103.19703568884245,0.31323029971040073],[103.19140752247571,0.30648146961266937],[103.19482940133935,0.30346189613918434],[103.20047966837183,0.3101762956466223],[103.20050609151437,0.3102026266107393]]]]},"properties":{"Id":0,"Persil":"32-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '37-11', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16208813282236, 0.30424491305850243, 103.17164030230514, 0.3143998937364283,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17164030230514,0.3111465767276115],[103.16789435046564,0.3143998937364283],[103.16208813282236,0.3074044368229605],[103.16572606060936,0.30424491305850243],[103.17164030230514,0.3111465767276115]]]]},"properties":{"Id":0,"Persil":"37-11","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '35-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17499576007582, 0.30525370946646696, 103.18440963160097, 0.31533025556681676,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18440963160097,0.31238134531758854],[103.18101418574486,0.31533025556681676],[103.18086265410072,0.31515342291351545],[103.17499576007582,0.30823238628682226],[103.17842545423264,0.30525370946646696],[103.18423012049828,0.3121718625739954],[103.18440963160097,0.31238134531758854]]]]},"properties":{"Id":0,"Persil":"35-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '42-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.13735275915022, 0.3100288293138189, 103.1420534948911, 0.31501962953347273,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1420534948911,0.3119196085701657],[103.13880605371668,0.31501962953347273],[103.13735275915022,0.31330592401803087],[103.14030394035547,0.31015882528151417],[103.14043324335829,0.3100288293138189],[103.1420534948911,0.3119196085701657]]]]},"properties":{"Id":0,"Persil":"42-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '33-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18800447757741, 0.3064814696126695, 103.19703568884245, 0.31609669986430156,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19703568884245,0.3132302997104009],[103.19372390088677,0.31609669986430156],[103.18800447757741,0.30939942118910974],[103.19140752247571,0.3064814696126695],[103.19703568884245,0.3132302997104009]]]]},"properties":{"Id":0,"Persil":"33-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '40-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14905718083777, 0.30958940399800206, 103.1555077341337, 0.31614517948441334,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15248275739911,0.30958940399800206],[103.1555077341337,0.31311944400859193],[103.15202380629093,0.31614517948441334],[103.14905718083777,0.3126832204975958],[103.15248275739911,0.30958940399800206]]]]},"properties":{"Id":0,"Persil":"40-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '38-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16035289319868, 0.3089145601498892, 103.16789435046566, 0.31697501345914836,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16378942868793,0.3094541905047611],[103.16789435046566,0.31439989373641314],[103.16492927956699,0.31697501345914836],[103.16075221681109,0.31202481385246844],[103.16035289319868,0.3115515801437046],[103.1633415357107,0.3089145601498892],[103.16378942868793,0.3094541905047611]]]]},"properties":{"Id":0,"Persil":"38-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-08', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20337315603722, 0.3105748066152763, 103.2098458777075, 0.3171378894711363,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20659930235175,0.3105748066152763],[103.2098458777075,0.314316269665347],[103.20659379951182,0.3171378894711363],[103.20337315603722,0.3134316720050487],[103.20339829336349,0.31340706071819024],[103.20659930235175,0.3105748066152763]]]]},"properties":{"Id":0,"Persil":"31-08","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '29-07', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21343066363603, 0.30843641370497193, 103.22237120077008, 0.3181779902574574,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22237120077008,0.3153244214897658],[103.21917414093826,0.3181779902574574],[103.21906424388835,0.318050143032486],[103.21450331423618,0.3124218087043911],[103.21343066363603,0.3111685527334996],[103.2165421546178,0.30843641370497193],[103.21910677595268,0.3113633639220102],[103.22156099937378,0.31435100339414507],[103.22237120077008,0.3153244214897658]]]]},"properties":{"Id":0,"Persil":"29-07","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '36-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17164030230514, 0.30823238628682226, 103.18101418574486, 0.31833200452039684,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18101418574486,0.31533025556681676],[103.17755788417823,0.31833200452039684],[103.17741706862942,0.31816767806075164],[103.17164030230514,0.3111465767276115],[103.17499576007582,0.30823238628682226],[103.18086265410072,0.31515342291351545],[103.18101418574486,0.31533025556681676]]]]},"properties":{"Id":0,"Persil":"36-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '43-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1340849819212, 0.313305924018011, 103.13917569578274, 0.3186454489491695,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.13917569578274,0.3154555069610225],[103.13573132930767,0.3186454489491695],[103.13553691433806,0.3184258115969752],[103.1340849819212,0.31673143811798193],[103.13723192721422,0.3134347770489418],[103.13735275915022,0.313305924018011],[103.13908295596275,0.31534614925399984],[103.13917569578274,0.3154555069610225]]]]},"properties":{"Id":0,"Persil":"43-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '34-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18440963160097, 0.30939942118910974, 103.19372390088677, 0.31912183729378574,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19372390088677,0.31609669986430156],[103.19028651675951,0.31912183729378574],[103.18860268932045,0.31722504516100036],[103.18563914720806,0.31363471902413687],[103.18440963160097,0.31238134531758854],[103.18800447757741,0.30939942118910974],[103.19372390088677,0.31609669986430156]]]]},"properties":{"Id":0,"Persil":"34-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '41-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1424694612169, 0.3107494658143767, 103.15022306441278, 0.31936950413099213,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15022306441278,0.3177166905088819],[103.14832915614782,0.31936950413099213],[103.1424694612169,0.3124050278464407],[103.14437572433185,0.3107494658143767],[103.15022306441278,0.3177166905088819]]]]},"properties":{"Id":0,"Persil":"41-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '39-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1589538093374, 0.31202481385246844, 103.16492927956699, 0.3186527560124282,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1589538093374,0.3136164897161797],[103.16075221681103,0.31202481385246844],[103.16492927956699,0.31697501345914836],[103.163170184631,0.3185027565299348],[103.16307920934214,0.31858176687886863],[103.16299746995324,0.3186527560124282],[103.1589538093374,0.3136164897161797]]]]},"properties":{"Id":0,"Persil":"39-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '32-08', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19703568884245, 0.31020262661075965, 103.20659379951182, 0.32024407513773234,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20659379951182,0.3171378894711363],[103.20301372772936,0.32024407513773234],[103.2022949444319,0.319381596018028],[103.19995721976548,0.3168279800144537],[103.19703568884245,0.31323029971040695],[103.20050609151437,0.31020262661075965],[103.20109778455742,0.310792255650761],[103.20120245615001,0.3108592158116131],[103.20339829336349,0.31340706071819024],[103.20337315603722,0.3134316720050487],[103.20659379951182,0.3171378894711363]]]]},"properties":{"Id":0,"Persil":"32-08","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '44-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.13135167811099, 0.31673143811798193, 103.13573132930767, 0.32136383118076306,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.13573132930767,0.3186454489491695],[103.13279612085118,0.32136383118076306],[103.1325276616386,0.3210392730873612],[103.13135167811099,0.31986874487716566],[103.1340849819212,0.31673143811798193],[103.13553691433806,0.3184258115969752],[103.13573132930767,0.3186454489491695]]]]},"properties":{"Id":0,"Persil":"44-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '37-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16789435046564, 0.3111465767276115, 103.17755788417823, 0.3215461752700776,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17755788417823,0.31833200452039684],[103.17396698711647,0.3215461752700776],[103.17380856764248,0.3213015972653429],[103.16789435046564,0.3143998937364283],[103.17164030230514,0.3111465767276115],[103.17741706862942,0.31816767806075164],[103.17755788417823,0.31833200452039684]]]]},"properties":{"Id":0,"Persil":"37-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '42-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.13917569578274, 0.31399605707011663, 103.14679966469676, 0.32227840153316784,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.14679966469676,0.3206907491457213],[103.14496177246494,0.32227840153316784],[103.13917569578274,0.3154555069610401],[103.1407515436857,0.31399605707011663],[103.14679966469676,0.3206907491457213]]]]},"properties":{"Id":0,"Persil":"42-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '40-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15370825108396, 0.31515812645196944, 103.161338952116, 0.32325959473172194,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15721193627681,0.31515812645196944],[103.16121363064084,0.31994523960601573],[103.161338952116,0.3200931462111965],[103.1576929754801,0.32325959473172194],[103.15370825108396,0.3182590364732543],[103.15721193627681,0.31515812645196944]]]]},"properties":{"Id":0,"Persil":"40-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-07', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20659379951182, 0.314316269665347, 103.2157718297961, 0.32415793734553827,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2157718297961,0.3212147455871063],[103.21246587601392,0.32415793734553827],[103.20659379951182,0.3171378894711363],[103.2098458777075,0.314316269665347],[103.2157718297961,0.3212147455871063]]]]},"properties":{"Id":0,"Persil":"31-07","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '38-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16492927956698, 0.3143998937364283, 103.17396698711647, 0.3240865371296174,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17396698711647,0.3215461752700776],[103.17093190718417,0.3240865371296174],[103.17081205206443,0.32394666954156337],[103.16492927956698,0.3169750134591386],[103.16789435046564,0.3143998937364283],[103.17380856764248,0.3213015972653429],[103.17396698711647,0.3215461752700776]]]]},"properties":{"Id":0,"Persil":"38-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '45-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.12835795302148, 0.31986874487716566, 103.13279612085118, 0.3243521505763977,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.13279612085118,0.32136383118076306],[103.12956943085882,0.3243521505763977],[103.12949873775446,0.3242662101729777],[103.12835795302148,0.3230560780582846],[103.12840482725676,0.32300617506712953],[103.13135167811099,0.31986874487716566],[103.1325276616386,0.3210392730873612],[103.13279612085118,0.32136383118076306]]]]},"properties":{"Id":0,"Persil":"45-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '36-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17755788417823, 0.31533025556681676, 103.18700328877473, 0.3250694261718444,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18700328877473,0.3219294229794965],[103.18333131148923,0.3250694261718444],[103.17755788417823,0.31833200452039684],[103.18101418574486,0.31533025556681676],[103.18221859091614,0.31641055974030957],[103.18682322995744,0.3216576333241198],[103.18700328877473,0.3219294229794965]]]]},"properties":{"Id":0,"Persil":"36-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '22-03', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.26058472071217, 0.3148070613827138, 103.26948708668117, 0.3251423024401024,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.26948708668117,0.322475238636227],[103.26649216098157,0.3251423024401024],[103.26058472071217,0.31814578936032634],[103.26233378681479,0.3166490505297949],[103.26173027137666,0.3159447808058775],[103.26306137532346,0.3148070613827138],[103.26365168788602,0.31551154688435773],[103.26948708668117,0.322475238636227]]]]},"properties":{"Id":0,"Persil":"22-03","Keterangan":"Belum Ditanam","HGU":null,"layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '29-06', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21917414093826, 0.3153244214897658, 103.22830435087204, 0.3251437479640294,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22830435087204,0.32238592953235634],[103.22514737226126,0.3251437479640294],[103.22501990774005,0.3249786023285188],[103.21917414093826,0.3181779902574574],[103.22237120077008,0.3153244214897658],[103.22712762771046,0.3210390562147552],[103.22830435087204,0.32238592953235634]]]]},"properties":{"Id":0,"Persil":"29-06","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '43-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.13573132930767, 0.3154555069610225, 103.1449617724649, 0.32523169283658376,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1449617724649,0.322278401533157],[103.14156121482051,0.32523169283658376],[103.13573132930767,0.3186454489491695],[103.13917569578274,0.3154555069610225],[103.1449617724649,0.322278401533157]]]]},"properties":{"Id":0,"Persil":"43-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '41-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14832915614782, 0.31771669050889884, 103.15419362382896, 0.3239937745784112,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15419362382896,0.3223263015352066],[103.15223814666555,0.3239937745784112],[103.14832915614782,0.31936950413100906],[103.15022306441278,0.31771669050889884],[103.15419362382896,0.3223263015352066]]]]},"properties":{"Id":0,"Persil":"41-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '32-07', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20301372772936, 0.3171378894711363, 103.21239217898741, 0.32710073460886063,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.21239217898741,0.32406983253940386],[103.20880439648809,0.32710073460886063],[103.20811263962382,0.3262869950796552],[103.20561221721302,0.32336204783942],[103.20301372772936,0.32024407513773234],[103.20659379951182,0.3171378894711363],[103.21239217898741,0.32406983253940386]]]]},"properties":{"Id":0,"Persil":"32-07","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '39-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16133895211597, 0.3169750134591386, 103.17093190718417, 0.3271923790127429,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17093190718417,0.3240865371296174],[103.16735570401319,0.3271923790127429],[103.16721489011718,0.32702805265393337],[103.16133895211597,0.3200931462111879],[103.16492927956698,0.3169750134591386],[103.17081205206443,0.32394666954156337],[103.17093190718417,0.3240865371296174]]]]},"properties":{"Id":0,"Persil":"39-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '46-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.12667475532885, 0.323056078058265, 103.12956943085884, 0.32606679520131093,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.12667475532885,0.3248480294886071],[103.12835795302148,0.323056078058265],[103.12949873775446,0.32426621017298685],[103.12956943085884,0.3243521505764103],[103.12771800707063,0.32606679520131093],[103.12667475532885,0.3248480294886071]]]]},"properties":{"Id":0,"Persil":"46-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '44-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.13279612085118, 0.3186454489491695, 103.14156121482051, 0.3280446838453326,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.14156121482051,0.32523169283658376],[103.13832219119041,0.3280446838453326],[103.13279612085118,0.32136383118076306],[103.13573132930767,0.3186454489491695],[103.14156121482051,0.32523169283658376]]]]},"properties":{"Id":0,"Persil":"44-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '30-06', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21601628745067, 0.31817799025749355, 103.22514737226126, 0.3281059344097829,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22514737226126,0.32514374796404044],[103.22175643209526,0.3281059344097829],[103.22150633198424,0.3278147251544333],[103.21601628745067,0.3213973610230167],[103.21917414093826,0.31817799025749355],[103.22501990774006,0.32497860232851383],[103.22514737226126,0.32514374796404044]]]]},"properties":{"Id":0,"Persil":"30-06","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '37-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17396698711647, 0.31833200452039684, 103.18333131148923, 0.32822881907891527,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18333131148923,0.3250694261718444],[103.17969345142453,0.32822881907891527],[103.17396698711647,0.3215461752700776],[103.17755788417823,0.31833200452039684],[103.18333131148923,0.3250694261718444]]]]},"properties":{"Id":0,"Persil":"37-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '42-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1449617724649, 0.31936950413098225, 103.15418953434546, 0.3292106966866727,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15418953434546,0.3263022405707341],[103.15084059050592,0.3292106966866727],[103.1449617724649,0.322278401533157],[103.14832915614782,0.31936950413098225],[103.15418953434546,0.3263022405707341]]]]},"properties":{"Id":0,"Persil":"42-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '26-04', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.24110188214975, 0.31862534175259777, 103.2511798846264, 0.3309571177788305,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2510096362013,0.3282025521324721],[103.24784595091492,0.3309571177788305],[103.24127450434312,0.32329098941682693],[103.24110188214975,0.3228543089677103],[103.24414613024688,0.3202038850269063],[103.2460269646787,0.31862534175259777],[103.24863624363755,0.32154952821971805],[103.24705162420241,0.3231641312158459],[103.2511798846264,0.3280543200968792],[103.2510096362013,0.3282025521324721]]]]},"properties":{"Id":0,"Persil":"26-04","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '40-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1576929754801, 0.3200931462111879, 103.16735570401319, 0.33043056018486294,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16735570401319,0.3271923790127429],[103.16362710308388,0.33043056018486294],[103.16348629069266,0.3302662338624355],[103.1576929754801,0.3232595947317186],[103.16133895211597,0.3200931462111879],[103.16721489011718,0.32702805265393337],[103.16735570401319,0.3271923790127429]]]]},"properties":{"Id":0,"Persil":"40-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '47-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.12199824078378, 0.32670299946275405, 103.12601382548043, 0.3306258870887849,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.12601382548043,0.32764507176478663],[103.12279520862013,0.3306258870887849],[103.12223945067224,0.32997425254099944],[103.12199824078378,0.32972506635187593],[103.12493120066573,0.32670299946275405],[103.12601382548043,0.32764507176478663]]]]},"properties":{"Id":0,"Persil":"47-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '38-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17093190718417, 0.3215461752700776, 103.17969345142453, 0.3308666527114837,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17969345142453,0.32822881907891527],[103.17665612540674,0.3308666527114837],[103.17481958870714,0.3285772852769505],[103.17093190718417,0.3240865371296174],[103.17396698711647,0.3215461752700776],[103.17969345142453,0.32822881907891527]]]]},"properties":{"Id":0,"Persil":"38-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '45-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.12956943085882, 0.32136383118076306, 103.13832219119041, 0.3309399456282861,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.13832219119041,0.3280446838453326],[103.1349884221493,0.3309399456282861],[103.12956943085882,0.3243521505763977],[103.13279612085118,0.32136383118076306],[103.13832219119041,0.3280446838453326]]]]},"properties":{"Id":0,"Persil":"45-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '36-08', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18333131148923, 0.3219294229795034, 103.19303949899883, 0.3344405198264941,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19303949899883,0.32905740572496117],[103.18979016140267,0.3318309746996719],[103.19154961625642,0.3344405198264941],[103.18947624532693,0.33198950570937025],[103.18333131148923,0.32506942617183826],[103.18700328877473,0.3219294229795034],[103.18851317990104,0.32420852985837906],[103.19303949899883,0.32905740572496117]]]]},"properties":{"Id":0,"Persil":"36-08","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '22-02', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.26649216098157, 0.322475238636227, 103.27536004827655, 0.33204983345763306,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.27512945795496,0.32961370951726954],[103.2724207379012,0.33204550606435423],[103.27232443989709,0.33204983345763306],[103.26649216098157,0.3251423024401024],[103.26948708668117,0.322475238636227],[103.27536004827655,0.3293987914146567],[103.27512945795496,0.32961370951726954]]]]},"properties":{"Id":0,"Persil":"22-02","Keterangan":"Belum Ditanam","HGU":null,"layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '43-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14156121482051, 0.322278401533157, 103.15084059050592, 0.3321638001905581,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15084059050592,0.3292106966866727],[103.14744022230126,0.3321638001905581],[103.14156121482051,0.32523169283658376],[103.1449617724649,0.322278401533157],[103.15084059050592,0.3292106966866727]]]]},"properties":{"Id":0,"Persil":"43-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '29-05', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.22514737226126, 0.32238592953235634, 103.23442404261976, 0.3324315998986011,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.23442404261976,0.32935804970314375],[103.23077234439693,0.3324315998986011],[103.22514737226126,0.3251437479640294],[103.22830435087204,0.32238592953235634],[103.23051173292416,0.3249124954909752],[103.23421285365181,0.3291077374487574],[103.23442404261976,0.32935804970314375]]]]},"properties":{"Id":0,"Persil":"29-05","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '27-04', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.23738886365021, 0.3228543089677103, 103.24784595091492, 0.3339969092551049,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.24784595091492,0.3309571177788305],[103.24435466309262,0.3339969092551049],[103.24342586763,0.33307039449129655],[103.24317063860329,0.3328157923010205],[103.23763559522875,0.32644149503658365],[103.23738886365021,0.32599174303034806],[103.24110188214975,0.3228543089677103],[103.24127450434312,0.32329098941682693],[103.24699700389196,0.32996892622747204],[103.24784595091492,0.3309571177788305]]]]},"properties":{"Id":0,"Persil":"27-04","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '41-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15418953434549, 0.3232595947317725, 103.16358684072718, 0.33332600016830344,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16358684072718,0.33038357450922823],[103.16021120160575,0.33332600016830344],[103.16010365694885,0.33320393927947695],[103.15712845611341,0.32973191622515685],[103.15418953434549,0.3263022405707582],[103.1576929754801,0.3232595947317725],[103.16057078990589,0.32674011934411024],[103.16348629069267,0.3302662338624426],[103.16358684072718,0.33038357450922823]]]]},"properties":{"Id":0,"Persil":"41-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '48-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1190988076546, 0.32972506635187593, 103.12279520862013, 0.33352272135280797,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.12279520862013,0.3306258870887849],[103.11966725910622,0.33352272135280797],[103.1190988076546,0.3328476704505034],[103.12199824078378,0.32972506635187593],[103.12223945067224,0.32997425254099944],[103.12279520862013,0.3306258870887849]]]]},"properties":{"Id":0,"Persil":"48-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '39-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16735570401319, 0.3240865371296236, 103.17705296077654, 0.33172958931719837,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17705296077654,0.33136133505710524],[103.1744382879988,0.3289339934738219],[103.17113871023449,0.33172958931719837],[103.16735570401319,0.3271923790127515],[103.1709319071842,0.3240865371296236],[103.17481958870715,0.32857728527696045],[103.17705296077654,0.33136133505710524]]]]},"properties":{"Id":0,"Persil":"39-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '46-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.12771800707063, 0.3243521505764103, 103.1349884221493, 0.3324837260274175,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.12771800707063,0.32606679520131093],[103.12956943085884,0.3243521505764103],[103.1349884221493,0.33093994562828805],[103.13321081978808,0.3324837260274175],[103.12771800707063,0.32606679520131093]]]]},"properties":{"Id":0,"Persil":"46-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '32-06', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20880439648809, 0.3239600554259259, 103.21852896337602, 0.3340217988505736,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.21852896337602,0.33092530726303127],[103.21489067274793,0.3340217988505736],[103.21437871314748,0.3334330068522705],[103.2106044361834,0.32921819135591673],[103.20880439648809,0.32710073460886063],[103.2125221261741,0.3239600554259259],[103.21259454086324,0.32404338862753834],[103.21246587601392,0.32415793734553827],[103.21804763041311,0.33081456487250804],[103.21826895075893,0.330622607221972],[103.21852896337602,0.33092530726303127]]]]},"properties":{"Id":0,"Persil":"32-06","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '30-05', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.22175643209526, 0.32514374796404044, 103.23088576262406, 0.3352153094990981,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22790955661023,0.33517317294660176],[103.2278625649745,0.3352153094990981],[103.22772371448221,0.335053645309837],[103.22772349777422,0.3350538317366901],[103.22175643209526,0.3281059344097829],[103.22514737226126,0.32514374796404044],[103.23077234439693,0.3324315998985958],[103.2308448950451,0.332525598594234],[103.23088576262406,0.3325770653130409],[103.22790955661023,0.33517317294660176]]]]},"properties":{"Id":0,"Persil":"30-05","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '44-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.13832219119041, 0.32523169283658376, 103.14744022230126, 0.3350501374946496,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.14744022230126,0.3321638001905581],[103.1441167194325,0.3350501374946496],[103.13832219119041,0.3280446838453326],[103.14156121482051,0.32523169283658376],[103.14744022230126,0.3321638001905581]]]]},"properties":{"Id":0,"Persil":"44-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '37-08', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17969345142453, 0.3250694261718444, 103.18947624532693, 0.3352080643937049,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18947624532693,0.331989505709389],[103.18576657681382,0.3352080643937049],[103.18566024421555,0.33508494890024326],[103.17969345142453,0.32822881907891527],[103.18333131148923,0.3250694261718444],[103.18947624532693,0.331989505709389]]]]},"properties":{"Id":0,"Persil":"37-08","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '28-04', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.23421285365181, 0.32599174303034806, 103.24327531230337, 0.3359466335511112,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.24327531230337,0.33288275481775886],[103.23998687565685,0.33590653164499995],[103.23994326109667,0.3359466335511112],[103.23442404261976,0.329358049703166],[103.23421285365181,0.32910773744875316],[103.23738886365021,0.32599174303034806],[103.23763559522875,0.32644149503658365],[103.24317063860329,0.3328157923010205],[103.24327531230337,0.33288275481775886]]]]},"properties":{"Id":0,"Persil":"28-04","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '42-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15084059050592, 0.3263022405707341, 103.16024671920121, 0.3363073616538816,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16024671920121,0.33336631188338833],[103.15686022066834,0.3363073616538816],[103.15671940848331,0.3361430344919754],[103.15084059050592,0.3292106966866725],[103.15418953434546,0.3263022405707341],[103.16010365694885,0.33320393927944897],[103.16024671920121,0.33336631188338833]]]]},"properties":{"Id":0,"Persil":"42-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '47-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.12279520862013, 0.32764507176478663, 103.13150092771065, 0.33688370870966416,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.13150092771065,0.3339686992586599],[103.12814439048566,0.33688370870966416],[103.1278853863146,0.33659421431161657],[103.12279520862013,0.3306258870887849],[103.12601382548043,0.32764507176478663],[103.12637790781278,0.3279618870196693],[103.13150092771065,0.3339686992586599]]]]},"properties":{"Id":0,"Persil":"47-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '49-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.11545421263759, 0.3328476704505034, 103.11966725910622, 0.33708708916823377,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.11966725910622,0.33352272135280797],[103.11581850055128,0.33708708916823377],[103.11545421263759,0.3366845235544276],[103.11550339140113,0.33663349549273597],[103.1190988076546,0.3328476704505034],[103.11966725910622,0.33352272135280797]]]]},"properties":{"Id":0,"Persil":"49-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '40-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16362710308388, 0.3271923790127515, 103.17113871023449, 0.3382041972787555,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16950243091011,0.3370793983000089],[103.17044168555834,0.3382041972787555],[103.16754734219941,0.33491293469628025],[103.16362710308388,0.3304305601848636],[103.16735570401319,0.3271923790127515],[103.17113871023449,0.33172958931719837],[103.16763124056824,0.334838568336947],[103.16950243091011,0.3370793983000089]]]]},"properties":{"Id":0,"Persil":"40-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '45-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1349884221493, 0.3280446838453326, 103.1441167194325, 0.3378415961302125,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1441167194325,0.3350501374946496],[103.140902451703,0.3378415961302125],[103.1349884221493,0.3309399456282861],[103.13832219119041,0.3280446838453326],[103.1441167194325,0.3350501374946496]]]]},"properties":{"Id":0,"Persil":"45-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '38-08', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17665612540674, 0.32822881907891527, 103.18576657681382, 0.3379382513608461,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18576657681382,0.3352080643937049],[103.18261978547575,0.3379382513608461],[103.1794194275148,0.3342326538749241],[103.17705295898038,0.3313613332482443],[103.17665612540674,0.3308666527114837],[103.17969345142453,0.32822881907891527],[103.18566024421555,0.33508494890024326],[103.18576657681382,0.3352080643937049]]]]},"properties":{"Id":0,"Persil":"38-08","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-05', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21826895075893, 0.3278147251544333, 103.2278625649745, 0.3383915671337882,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2278625649745,0.3352153094990981],[103.22433248971362,0.338380657118274],[103.2243195985006,0.3383915671337882],[103.2241695048516,0.33819804058184094],[103.2241696961064,0.3381978928796298],[103.22026763812686,0.3332675951204354],[103.21852896337602,0.33092530726303127],[103.21826895075893,0.330622607221972],[103.22150633198424,0.3278147251544333],[103.22175643209526,0.3281059344097829],[103.22772349777422,0.3350538317366901],[103.22772371448221,0.335053645309837],[103.2278625649745,0.3352153094990981]]]]},"properties":{"Id":0,"Persil":"31-05","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '22-01', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.2724207379012, 0.3293987914146567, 103.27819934784794, 0.33525299494567273,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.27536004827655,0.3293987914146567],[103.27819934784794,0.33274288457345536],[103.27499348929027,0.33525299494567273],[103.2724207379012,0.33204550606435423],[103.27536004827655,0.3293987914146567]]]]},"properties":{"Id":0,"Persil":"22-01","Keterangan":"Belum Ditanam","HGU":null,"layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '29-04', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.23077234439693, 0.329358049703166, 103.23994326109667, 0.33915065310018233,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.23994326109667,0.3359466335511112],[103.23652010781042,0.3390830046639875],[103.23645879299565,0.33915065310018233],[103.23088734051956,0.3325756889317511],[103.23088576262406,0.3325770653130409],[103.2308448950451,0.332525598594234],[103.23077234439693,0.3324315998985958],[103.23442404261976,0.329358049703166],[103.23994326109667,0.3359466335511112]]]]},"properties":{"Id":0,"Persil":"29-04","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '43-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14744022230126, 0.3292106966866725, 103.15686022066834, 0.3392602773791829,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15686022066834,0.3363073616538816],[103.15346004320554,0.3392602773791829],[103.15331923157696,0.33909595115369323],[103.14744022230126,0.3321638001905581],[103.15084059050592,0.3292106966866725],[103.15671940848331,0.3361430344919754],[103.15686022066834,0.3363073616538816]]]]},"properties":{"Id":0,"Persil":"43-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '48-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.11966725910622, 0.3306258870887849, 103.12814439048566, 0.3397162795920733,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.12814439048566,0.33688370870966416],[103.12488276452706,0.3397162795920733],[103.11966725910622,0.33352272135280797],[103.12279520862013,0.3306258870887849],[103.1278853863146,0.33659421431161657],[103.12814439048566,0.33688370870966416]]]]},"properties":{"Id":0,"Persil":"48-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '41-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16024671920121, 0.3304305601848636, 103.17044168555834, 0.34005145040792933,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16947414134809,0.33710396673065807],[103.17044168555834,0.3382041972787555],[103.16899989384729,0.3394421584814035],[103.16791567975115,0.33821158819308605],[103.16619122091264,0.33963252276523825],[103.16633895224703,0.3398267561527797],[103.16608022474325,0.34005145040792933],[103.16591405321797,0.33986101903046034],[103.16024671920121,0.3333663118833847],[103.16362710308388,0.3304305601848636],[103.16754734219941,0.33491293469628025],[103.16947414134809,0.33710396673065807]]]]},"properties":{"Id":0,"Persil":"41-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '46-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.13321081978808, 0.33093994562828805, 103.140902451703, 0.33938852684789356,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.13321081978808,0.3324837260274175],[103.1349884221493,0.33093994562828805],[103.140902451703,0.3378415961302045],[103.13912120880528,0.33938852684789356],[103.13321081978808,0.3324837260274175]]]]},"properties":{"Id":0,"Persil":"46-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '23-01', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.26906470989913, 0.33204550606435423, 103.27796600300665, 0.34191610581961895,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.27796600300665,0.3390391552429903],[103.27482593723417,0.34191610581961895],[103.26906470989913,0.33492658011587045],[103.27232443989709,0.33204983345763306],[103.2724207379012,0.33204550606435423],[103.27499348929027,0.33525299494567273],[103.27796600300665,0.3390391552429903]]]]},"properties":{"Id":0,"Persil":"23-01","Keterangan":"Belum Ditanam","HGU":null,"layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '37-07', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18576657681382, 0.331989505709389, 103.19529624080866, 0.3419635814686951,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19529624080866,0.338754552669667],[103.19160117657223,0.3419635814686951],[103.18576657681382,0.3352080643937049],[103.18947624532693,0.331989505709389],[103.18953344749242,0.33205392376381193],[103.19154961625627,0.33444052073077885],[103.1947311510137,0.3380895336068612],[103.19529624080866,0.338754552669667]]]]},"properties":{"Id":0,"Persil":"37-07","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '44-10', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1441167194325, 0.3321638001905581, 103.15346004320553, 0.3422199600106603,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15346004320553,0.3392602773791829],[103.15005205942916,0.3422199600106603],[103.14991124835953,0.342055633817217],[103.1441167194325,0.33505013749464957],[103.14744022230126,0.3321638001905581],[103.15331923157696,0.3390959511536928],[103.15346004320553,0.3392602773791829]]]]},"properties":{"Id":0,"Persil":"44-10","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '49-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.11581850055128, 0.33352272135280797, 103.12488276452706, 0.34296715783789994,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.12488276452706,0.3397162795920733],[103.12113945227595,0.34296715783789994],[103.11581850055128,0.33708708916823377],[103.11966725910622,0.33352272135280797],[103.12488276452706,0.3397162795920733]]]]},"properties":{"Id":0,"Persil":"49-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '42-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15686022066834, 0.33336631188338833, 103.16608022474325, 0.342981248582694,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16608022474325,0.34005145040791546],[103.16270665769436,0.342981248582694],[103.15686022066834,0.33630736165388153],[103.16024671920121,0.33336631188338833],[103.16591405321797,0.3398610190304563],[103.16608022474325,0.34005145040791546]]]]},"properties":{"Id":0,"Persil":"42-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '47-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.12814439048566, 0.3339686992586599, 103.13741465921547, 0.3436579224471065,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.13741465921547,0.3408705863801787],[103.13420510988456,0.3436579224471065],[103.12814439048566,0.33688370870966416],[103.13150092771065,0.3339686992586599],[103.13160190550748,0.3340870974505359],[103.13741465921547,0.3408705863801787]]]]},"properties":{"Id":0,"Persil":"47-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '33-05', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20750020573836, 0.3334330068522705, 103.22100667698963, 0.3440537431590509,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.22100667698963,0.34119533363125976],[103.22097197523803,0.34122470209285066],[103.2177286902587,0.3440537431590509],[103.21744226363126,0.3436960054825476],[103.21744255671372,0.3436957535406635],[103.21465581492849,0.3402161748789402],[103.2116835638117,0.3369081747503815],[103.20821958843206,0.34033971515419126],[103.20814766602382,0.3404109639339905],[103.20750020573836,0.33967823415355614],[103.20753877756394,0.33964319849024105],[103.21086009122112,0.33662634795109003],[103.2111311682927,0.33638033126350564],[103.21437871314748,0.3334330068522705],[103.21489067274793,0.3340217988505736],[103.21658306454965,0.33580468609727293],[103.22072801060604,0.3408558312477011],[103.22072804636343,0.34085580363311363],[103.22100667698963,0.34119533363125976]]]]},"properties":{"Id":0,"Persil":"33-05","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '38-07', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18261978547575, 0.3352080643937049, 103.19160117657223, 0.3448176258936879,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19160117657223,0.3419635814686951],[103.18831484762187,0.3448176258936879],[103.18261978547575,0.3379382513608461],[103.18576657681382,0.3352080643937049],[103.19160117657223,0.3419635814686951]]]]},"properties":{"Id":0,"Persil":"38-07","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '24-01', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.26554197825023, 0.33492658011587045, 103.27482593723417, 0.3449458540671669,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.27482593723417,0.34191610581961895],[103.2713373527744,0.3449458540671669],[103.26554197825023,0.3379828512739022],[103.26906470989913,0.33492658011587045],[103.27482593723417,0.34191610581961895]]]]},"properties":{"Id":0,"Persil":"24-01","Keterangan":"Belum Ditanam","HGU":null,"layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '45-10', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14246934993584, 0.33698299995613984, 103.15005205942917, 0.3451476319992685,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.14571547156453,0.33698299995613984],[103.14991124835953,0.3420556338172228],[103.15005205942917,0.3422199600106961],[103.1466809200462,0.3451476319992685],[103.14654010953065,0.3449833058372343],[103.14246934993584,0.33982651735884534],[103.14571547156453,0.33698299995613984]]]]},"properties":{"Id":0,"Persil":"45-10","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '43-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15346004320553, 0.33630736165388153, 103.16270665769436, 0.3459908847676626,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16270665769436,0.342981248582694],[103.15924114472038,0.3459908847676626],[103.15346004320553,0.3392602773791829],[103.15686022066834,0.33630736165388153],[103.16270665769436,0.342981248582694]]]]},"properties":{"Id":0,"Persil":"43-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '23-00', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.27482593723417, 0.3390391552429903, 103.28110657387118, 0.34550831039397384,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.28110657387118,0.342711952268881],[103.27788352800275,0.34550831039397384],[103.27482593723417,0.34191610581961895],[103.27796600300665,0.3390391552429903],[103.28103679853963,0.3426226795412528],[103.28110657387118,0.342711952268881]]]]},"properties":{"Id":0,"Persil":"23-00","Keterangan":"Belum Ditanam","HGU":null,"layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '50-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.11233342836245, 0.3366845235544511, 103.12113945227595, 0.34608204158292005,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.11581850055128,0.3370870891682147],[103.12113945227595,0.3429671578379058],[103.11755271773761,0.34608204158292005],[103.11251947196375,0.34014233246157527],[103.11251951418853,0.34014229335716023],[103.11233342836245,0.3399226593331332],[103.1154542126376,0.3366845235544511],[103.11581850055128,0.3370870891682147]]]]},"properties":{"Id":0,"Persil":"50-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '48-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.12488276452706, 0.33688370870966416, 103.13420510988456, 0.34667893145832757,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.13420510988456,0.3436579224471065],[103.1307264763145,0.34667893145832757],[103.12488276452706,0.3397162795920733],[103.12814439048566,0.33688370870966416],[103.13420510988456,0.3436579224471065]]]]},"properties":{"Id":0,"Persil":"48-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '51-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.10976330506769, 0.3399226593331332, 103.11755271773761, 0.3475150869523086,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.11251951418853,0.34014229335716023],[103.11251947196375,0.34014233246157527],[103.11755271773761,0.34608204158292005],[103.11588974444322,0.3475150869523086],[103.11580699313825,0.34744939501555816],[103.10976330506769,0.3426948187969662],[103.1123317768441,0.3399243729498508],[103.11233342836245,0.3399226593331332],[103.11251951418853,0.34014229335716023]]]]},"properties":{"Id":0,"Persil":"51-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '25-01', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.26209189879576, 0.3379828512739022, 103.2713373527744, 0.3477726169576916,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2713373527744,0.3449458540671669],[103.26808248183718,0.3477726169576916],[103.26209189879576,0.34092203587153996],[103.26554197825023,0.3379828512739022],[103.2713373527744,0.3449458540671669]]]]},"properties":{"Id":0,"Persil":"25-01","Keterangan":"Belum Ditanam","HGU":null,"layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '46-10', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.13741465921547, 0.3378415961302045, 103.14455950969509, 0.3452014449930311,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.14455950969509,0.3424743032414016],[103.14112574387956,0.3452014449930311],[103.13741465921547,0.34087058638017415],[103.140902451703,0.3378415961302045],[103.14455950969509,0.3424743032414016]]]]},"properties":{"Id":0,"Persil":"46-10","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '37-06', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19160117657223, 0.338754552669667, 103.20131441031337, 0.3487164173105598,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.20131441031337,0.345645989180632],[103.19770879425847,0.3487164173105598],[103.19160117657223,0.3419635814686951],[103.19529624080866,0.338754552669667],[103.19765903088307,0.34153517745158257],[103.20131441031337,0.345645989180632]]]]},"properties":{"Id":0,"Persil":"37-06","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '44-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15005205942916, 0.3392602773791829, 103.15924114472038, 0.3489573700504158,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15924114472038,0.3459908847676626],[103.15582530333091,0.3489573700504158],[103.15005205942916,0.3422199600106603],[103.15346004320553,0.3392602773791829],[103.15924114472038,0.3459908847676626]]]]},"properties":{"Id":0,"Persil":"44-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '49-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.12113945227595, 0.3397162795920733, 103.1307264763145, 0.34977321256392924,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1307264763145,0.34667893145832757],[103.12716345624449,0.34977321256392924],[103.12113945227595,0.34296715783789994],[103.12488276452706,0.3397162795920733],[103.1307264763145,0.34667893145832757]]]]},"properties":{"Id":0,"Persil":"49-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '42-08', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16270665769436, 0.3398267561527797, 103.17205601437921, 0.34981795539681104,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17205601437921,0.3468996828727541],[103.16869569379546,0.34981795539681104],[103.16270665769436,0.342981248582695],[103.16608022474325,0.34005145040792933],[103.16633895224703,0.3398267561527797],[103.16942669103744,0.34388648327319576],[103.17205601437921,0.3468996828727541]]]]},"properties":{"Id":0,"Persil":"42-08","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '47-10', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.13420510988456, 0.3408705863801787, 103.14346947610098, 0.3508851771067315,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.14346947610098,0.34793660446991304],[103.14007424164622,0.3508851771067315],[103.13992587368777,0.35071202942721247],[103.13420510988456,0.3436579224471065],[103.13741465921547,0.3408705863801787],[103.14332866701261,0.34777227743340505],[103.14346947610098,0.34793660446991304]]]]},"properties":{"Id":0,"Persil":"47-10","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '38-06', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18831484762187, 0.3419635814686951, 103.19770879425847, 0.35163819555762754,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19770879425847,0.3487164173105598],[103.19445628667759,0.35163819555762754],[103.18831484762187,0.3448176258936879],[103.19160117657223,0.3419635814686951],[103.19770879425847,0.3487164173105598]]]]},"properties":{"Id":0,"Persil":"38-06","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '24-00', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.27132815230772, 0.34191610581961895, 103.27788352800275, 0.34858288021459927,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.27132815230772,0.3449538444269264],[103.2713373527744,0.3449458540671669],[103.27482593723417,0.34191610581961895],[103.27788352800275,0.34550831039397384],[103.27434036944237,0.34858288021459927],[103.27132815230772,0.3449538444269264]]]]},"properties":{"Id":0,"Persil":"24-00","Keterangan":"Belum Ditanam","HGU":null,"layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '45-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1466809200462, 0.3422199600106603, 103.15582530333091, 0.35184808231035886,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15582530333091,0.3489573700504158],[103.15249669817506,0.35184808231035886],[103.1466809200462,0.3451476319992736],[103.15005205942916,0.3422199600106603],[103.15582530333091,0.3489573700504158]]]]},"properties":{"Id":0,"Persil":"45-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '43-08', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15924114472038, 0.342981248582694, 103.16869569379544, 0.3528926655142637,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16869569379544,0.3498179553968083],[103.16515522495838,0.3528926655142637],[103.15924114472038,0.3459908847676626],[103.16270665769436,0.342981248582694],[103.16869569379544,0.3498179553968083]]]]},"properties":{"Id":0,"Persil":"43-08","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '50-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.11755271773761, 0.34296715783789994, 103.12716345624449, 0.352983685035279,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.12716345624449,0.34977321256392924],[103.12346662574794,0.352983685035279],[103.11755271773761,0.34608204158292605],[103.12113945227595,0.34296715783789994],[103.12716345624449,0.34977321256392924]]]]},"properties":{"Id":0,"Persil":"50-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '51-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.11588974444322, 0.34608204158292605, 103.12346662574794, 0.35330157629125397,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.12346662574794,0.352983685035279],[103.12317889518917,0.35330157629125397],[103.11588974444322,0.34751508695229916],[103.11755271773761,0.34608204158292605],[103.12346662574794,0.352983685035279]]]]},"properties":{"Id":0,"Persil":"51-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '48-10', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1307264763145, 0.3436579224471065, 103.14007424164622, 0.3538059532318044,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.14007424164622,0.3508851771067315],[103.13671099767049,0.3538059532318044],[103.13657018969816,0.3536416271611404],[103.1307264763145,0.34667893145832757],[103.13420510988456,0.3436579224471065],[103.13992587368777,0.35071202942721247],[103.14007424164622,0.3508851771067315]]]]},"properties":{"Id":0,"Persil":"48-10","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '46-09', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14346947610098, 0.3451476319992737, 103.15249669817506, 0.3546740120565584,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15249669817506,0.3518480823103589],[103.14924267566217,0.3546740120565584],[103.14346947610098,0.34793660446991304],[103.14668092004621,0.3451476319992737],[103.15249669817506,0.3518480823103589]]]]},"properties":{"Id":0,"Persil":"46-09","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '50-10', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.12317889518917, 0.3497732125639655, 103.13340088920211, 0.3593977321344456,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.13312440654829,0.3565618766495933],[103.13340088920211,0.35689388245188586],[103.13037754158316,0.3593977321344456],[103.12761958552004,0.357037451527377],[103.12489090779937,0.3547418613627763],[103.12317889518917,0.35330157629125],[103.12346662574794,0.3529836850352802],[103.12716345624449,0.3497732125639655],[103.13312440654829,0.3565618766495933]]]]},"properties":{"Id":0,"Persil":"50-10","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '44-08', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15582530333091, 0.3459908847676626, 103.16515522495838, 0.35585914952794667,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16515522495838,0.3528926655142637],[103.1617393592301,0.35585914952794667],[103.15582530333091,0.3489573700504158],[103.15924114472038,0.3459908847676626],[103.16515522495838,0.3528926655142637]]]]},"properties":{"Id":0,"Persil":"44-08","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '42-07', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16869569379546, 0.3468996828727541, 103.17658830076905, 0.35667775239917576,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17504656770129,0.3534965959979169],[103.17643665107289,0.35505790014864697],[103.17474583884376,0.3565172377560996],[103.17478565956493,0.35656705471737754],[103.17465819267414,0.35667775239917576],[103.16869569379546,0.34981795539681104],[103.17205601437921,0.3468996828727541],[103.17658830076905,0.35209369209468694],[103.17504656770129,0.3534965959979169]]]]},"properties":{"Id":0,"Persil":"42-07","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '49-10', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.12716345624449, 0.34667893145832757, 103.13671099767049, 0.35689388245188497,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.13671099767049,0.3538059532318044],[103.13340088920211,0.35689388245188497],[103.13312440654829,0.35656187664959177],[103.12716345624449,0.34977321256392924],[103.1307264763145,0.34667893145832757],[103.13657018969816,0.3536416271611404],[103.13671099767049,0.3538059532318044]]]]},"properties":{"Id":0,"Persil":"49-10","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '47-09', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14007424164622, 0.34793660446991304, 103.14924267566217, 0.35766282354168155,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.14598315484643,0.35758433397286704],[103.14588239939539,0.35766282354168155],[103.14007424164622,0.3508851771067315],[103.14346947610098,0.34793660446991304],[103.14924267566217,0.3546740120565584],[103.14598315484643,0.35758433397286704]]]]},"properties":{"Id":0,"Persil":"47-09","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '38-05', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19445628667759, 0.34857044618867394, 103.2041152762824, 0.358947399866679,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2008024978501,0.358947399866679],[103.20056587226989,0.35867488838906053],[103.2005658289227,0.3586749272295496],[103.19735579721133,0.3551244312166906],[103.19445628667759,0.35163819555763126],[103.19770879425847,0.3487164173105564],[103.19793687174685,0.34857044618867394],[103.20036350797265,0.3515376061650742],[103.20388453327405,0.35570125312770096],[103.20388133266461,0.35570412099087423],[103.2041152762824,0.3559689607259741],[103.2041127518207,0.35597112434258527],[103.2008024978501,0.358947399866679]]]]},"properties":{"Id":0,"Persil":"38-05","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '45-08', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15249669817506, 0.3489573700504158, 103.1617393592301, 0.35874986056271263,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1617393592301,0.35585914952794667],[103.15841073208462,0.35874986056271263],[103.15249669817506,0.3518480823103589],[103.15582530333091,0.3489573700504158],[103.1617393592301,0.35585914952794667]]]]},"properties":{"Id":0,"Persil":"45-08","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '43-07', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16515522495838, 0.3498179553968083, 103.17465819267414, 0.35980360935410916,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17465819267414,0.3566777523991821],[103.17105880321492,0.35980360935410916],[103.16515522495838,0.3528926655142637],[103.16869569379544,0.3498179553968083],[103.17465819267414,0.3566777523991821]]]]},"properties":{"Id":0,"Persil":"43-07","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '48-09', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.13671099767049, 0.3508851771067315, 103.14588239939539, 0.3604411755418285,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.14238185417908,0.36038977990030485],[103.1423245033416,0.3604411755418285],[103.1422248486422,0.3603228537819895],[103.13671099767049,0.3538059532318044],[103.14007424164622,0.3508851771067315],[103.14588239939539,0.35766282354168155],[103.14238185417908,0.36038977990030485]]]]},"properties":{"Id":0,"Persil":"48-09","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '50-09', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.13037754158316, 0.35689388245188497, 103.1360084401501, 0.3606444809364113,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1360084401501,0.36008693691997673],[103.13533478697987,0.3606444809364113],[103.13224975145586,0.3585744933718841],[103.13078332030777,0.3597450011447719],[103.13037754158316,0.3593977321344289],[103.13340088920211,0.35689388245188497],[103.1360084401501,0.36008693691997673]]]]},"properties":{"Id":0,"Persil":"50-09","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '46-08', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14924267566217, 0.3518480823103589, 103.15841073208462, 0.3615794235206105,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15841073208462,0.35874986056271263],[103.15524153891072,0.3615794235206105],[103.14924267566217,0.3546740120565584],[103.15249669817506,0.3518480823103589],[103.15841073208462,0.35874986056271263]]]]},"properties":{"Id":0,"Persil":"46-08","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '44-07', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1617393592301, 0.3528926655142637, 103.17105880321492, 0.36276097112184025,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17105880321492,0.35980360935410916],[103.16765341804587,0.36276097112184025],[103.1617393592301,0.35585914952794667],[103.16515522495838,0.3528926655142637],[103.17105880321492,0.35980360935410916]]]]},"properties":{"Id":0,"Persil":"44-07","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '49-09', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.13340088920211, 0.3538059532318044, 103.1423245033416, 0.3635193704274436,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1423245033416,0.3604411755418285],[103.13888963097362,0.3635193704274436],[103.1360084401501,0.36008693691997673],[103.13340088920211,0.35689388245188497],[103.13671099767049,0.3538059532318044],[103.1422248486422,0.3603228537819895],[103.1423245033416,0.3604411755418285]]]]},"properties":{"Id":0,"Persil":"49-09","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '47-08', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14588239939542, 0.3546740120565616, 103.15524153891072, 0.3643470579718456,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15212253511301,0.3643470579718456],[103.1504854624119,0.3625427762660629],[103.14588239939542,0.35766282354168305],[103.14598315484645,0.3575843339728608],[103.14924267566217,0.3546740120565616],[103.15524153891072,0.3615794235206034],[103.15215546081768,0.3643184919307845],[103.15215518580263,0.364318181334064],[103.15212253511301,0.3643470579718456]]]]},"properties":{"Id":0,"Persil":"47-08","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '45-07', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15841073208462, 0.35585914952794667, 103.16765341804587, 0.36555841835120123,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16765341804587,0.36276097112184025],[103.16443215947696,0.36555841835120123],[103.15841073208462,0.35874986056271263],[103.1617393592301,0.35585914952794667],[103.16765341804587,0.36276097112184025]]]]},"properties":{"Id":0,"Persil":"45-07","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '43-06', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17105880321495, 0.35656705471737754, 103.18081515782589, 0.36670547399986,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18081515782589,0.3633687129765145],[103.17697288659085,0.36670547399986],[103.17105880321495,0.35980360935411054],[103.17465819267414,0.35667775239917576],[103.17478565956493,0.35656705471737754],[103.17733605144241,0.3596206953353236],[103.1807439193676,0.3632838874607879],[103.18081515782589,0.3633687129765145]]]]},"properties":{"Id":0,"Persil":"43-06","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '46-07', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15524153891072, 0.35874986056271263, 103.16443215947696, 0.36840289275325383,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16443215947696,0.36555841835120123],[103.16130717945921,0.36840289275325383],[103.15799027986145,0.3642994672740068],[103.15524153891072,0.3615794235206105],[103.15841073208462,0.35874986056271263],[103.16443215947696,0.36555841835120123]]]]},"properties":{"Id":0,"Persil":"46-07","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '47-07', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15212253511301, 0.3615794235206034, 103.16158579230549, 0.36874757262272534,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16130717945921,0.3684028927532473],[103.16158579230549,0.36874757262272534],[103.15794138214643,0.3644813473697103],[103.15466057991996,0.3671477286468849],[103.15453623809525,0.36700729905869867],[103.15212253511301,0.3643470579718456],[103.1521551858026,0.364318181334064],[103.15215546081768,0.3643184919307845],[103.15524153891072,0.3615794235206034],[103.15799027986145,0.36429946727400175],[103.16130717945921,0.3684028927532473]]]]},"properties":{"Id":0,"Persil":"47-07","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '44-06', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16765341804587, 0.35980360935410916, 103.17697288659085, 0.36969629094044926,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17697288659085,0.3667054739998546],[103.17352895242801,0.36969629094044926],[103.16765341804587,0.36276097112184025],[103.17105880321492,0.35980360935410916],[103.17697288659085,0.3667054739998546]]]]},"properties":{"Id":0,"Persil":"44-06","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '45-06', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16443215947696, 0.36276097112184025, 103.17352895242801, 0.372413648996089,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17352895242801,0.36969629094044926],[103.1703998936408,0.372413648996089],[103.16443215947696,0.36555841835120123],[103.16765341804587,0.36276097112184025],[103.17352895242801,0.36969629094044926]]]]},"properties":{"Id":0,"Persil":"45-06","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '43-05', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17697288659085, 0.3633687129765145, 103.18715887572806, 0.3741202805764816,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18330378688054,0.3741202805764816],[103.18304637218684,0.37381822137802667],[103.18304613341333,0.37381843027919215],[103.18286529861572,0.37360344396847134],[103.17697288659085,0.36670547399986],[103.18081515782589,0.3633687129765145],[103.18330858276265,0.3663377036971608],[103.18690626997358,0.3704412137672095],[103.1869070999429,0.37044048679018454],[103.18715887572806,0.37072648761694227],[103.18693657866596,0.3709124006605483],[103.18330378688054,0.3741202805764816]]]]},"properties":{"Id":0,"Persil":"43-05","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '46-06', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16130717945921, 0.36555841835120123, 103.1703998936408, 0.3753593026633671,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1703998936408,0.372413648996089],[103.16713802621915,0.3753593026633671],[103.1649411038423,0.37276956031751907],[103.16158579230549,0.36874757262274477],[103.16130717945921,0.36840289275325383],[103.16443215947696,0.36555841835120123],[103.1703998936408,0.372413648996089]]]]},"properties":{"Id":0,"Persil":"46-06","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '44-05', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17352895242803, 0.36670547399986, 103.18330378688054, 0.3771398460780468,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18330378688054,0.3741202805764816],[103.18313135140951,0.37427254663828324],[103.17993375585488,0.3771398460780468],[103.17963586349127,0.3767935762987241],[103.17963593886246,0.3767935121902364],[103.17352895242803,0.3696962909404603],[103.17697288659085,0.36670547399986],[103.18286529861572,0.37360344396847134],[103.18304613341333,0.37381843027919215],[103.18304637218684,0.37381822137802667],[103.18330378688054,0.3741202805764816]]]]},"properties":{"Id":0,"Persil":"44-05","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '45-05', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17039989364082, 0.3696962909404603, 103.17993375585488, 0.37968041121848156,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17963593886246,0.3767935121902364],[103.17963586349127,0.3767935762987241],[103.17993375585488,0.3771398460780468],[103.17993155735444,0.3771418174798118],[103.17670807830345,0.37968041121848156],[103.17651733345716,0.37944609892871023],[103.17651754741921,0.37944591693977714],[103.17645192545558,0.37936575129713596],[103.17039989364082,0.37241364899608204],[103.17352895242803,0.3696962909404603],[103.17963593886246,0.3767935121902364]]]]},"properties":{"Id":0,"Persil":"45-05","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '46-05', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16713802621915, 0.37241364899608204, 103.17670807830345, 0.3825708716007357,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17645192545558,0.37936575129713596],[103.17651754741921,0.37944591693977714],[103.17651733345716,0.37944609892871023],[103.17670807830345,0.37968041121848156],[103.17670609600383,0.37968197234026435],[103.17357034078428,0.3825708716007357],[103.17337113066979,0.38235346554294625],[103.16933008135173,0.3779433129499694],[103.16713802621915,0.3753593026633616],[103.17039989364082,0.37241364899608204],[103.17645192545558,0.37936575129713596]]]]},"properties":{"Id":0,"Persil":"46-05","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '25-00', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.26808248183718, 0.3449538444269264, 103.27434036944237, 0.3513534360236263,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.27434036944237,0.34858288021459927],[103.27114850797503,0.3513534360236263],[103.26808248183718,0.3477726169576916],[103.27132815230772,0.3449538444269264],[103.27434036944237,0.34858288021459927]]]]},"properties":{"Id":0,"Persil":"25-00","Keterangan":"Belum Ditanam","HGU":null,"layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '36-13', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15636457013667, 0.2897348141157782, 103.16175440363111, 0.2954986020016076,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16175440363111,0.2925474604592638],[103.15843849750374,0.2954986020016076],[103.15636457013667,0.2930210740193044],[103.15738958961414,0.2919310297920026],[103.15945478905913,0.2897348141157782],[103.16175440363111,0.2925474604592638]]]]},"properties":{"Id":0,"Persil":"36-13","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '32-05', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21658306454965, 0.33580468609727293, 103.2207280502969, 0.3408558312477011,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2207280502969,0.34085580036174484],[103.22072801060604,0.3408558312477011],[103.21658306454965,0.33580468609727293],[103.2207280502969,0.34085580036174484]]]]},"properties":{"Id":0,"Persil":"32-05","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '32-05', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.21489067274793, 0.33092530726303127, 103.2243195985006, 0.3383915671337882,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.21658306454965,0.33580468609727293],[103.21489067274793,0.3340217988505736],[103.21852896337602,0.33092530726303127],[103.22026763812686,0.3332675951204354],[103.2241696961064,0.3381978928796298],[103.2241695048516,0.33819804058184094],[103.2243195985006,0.3383915671337882],[103.21977357007225,0.3332625035761098],[103.21658306454965,0.33580468609727293]]]]},"properties":{"Id":0,"Persil":"32-05","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '35-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.18101418574486, 0.31238134531759426, 103.1856391472081, 0.31641055974031057,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1856391472081,0.31363471902414447],[103.18221859091614,0.31641055974031057],[103.18101418574486,0.31533025556684874],[103.184409631601,0.31238134531759426],[103.1856391472081,0.31363471902414447]]]]},"properties":{"Id":0,"Persil":"35-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-13', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17234957375986, 0.27402991364663165, 103.17883455686196, 0.2823911762364262,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17883455686196,0.2808217847801982],[103.17702759079465,0.2823911762364262],[103.17234957375986,0.27706408383158154],[103.17403365357691,0.2755128490431366],[103.17279283050283,0.27402991364663165],[103.17409872816619,0.27545271796203696],[103.17883455686196,0.2808217847801982]]]]},"properties":{"Id":0,"Persil":"31-13","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '45-10', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.140902451703, 0.3350501374946575, 103.14571547156453, 0.33982651735884534,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.14571547156453,0.33698299995613984],[103.14246934993584,0.33982651735884534],[103.140902451703,0.3378415961302045],[103.1441167194325,0.3350501374946575],[103.14571547156453,0.33698299995613984]]]]},"properties":{"Id":0,"Persil":"45-10","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '46-10', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14112574387956, 0.3424743032414016, 103.1466809200462, 0.34793660446992575,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.14455950969509,0.3424743032414016],[103.14654010953065,0.3449833058372343],[103.1466809200462,0.3451476319992685],[103.14346947610098,0.34793660446992575],[103.1433286670126,0.34777227743340133],[103.14112574387956,0.3452014449930311],[103.14455950969509,0.3424743032414016]]]]},"properties":{"Id":0,"Persil":"46-10","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '46-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.12493120066573, 0.3248480294886071, 103.12771800707063, 0.32764507176478685,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.12771800707063,0.32606679520131093],[103.12601382548043,0.32764507176478685],[103.12493120066573,0.3267029994627662],[103.12496724043429,0.32666586459663904],[103.12667475532885,0.3248480294886071],[103.12771800707063,0.32606679520131093]]]]},"properties":{"Id":0,"Persil":"46-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '46-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.12601382548043, 0.32606679520131093, 103.13321081978808, 0.33396869925867495,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.13321081978808,0.3324837260274175],[103.13150092771065,0.33396869925867495],[103.1263779078128,0.3279618870196616],[103.12601382548043,0.32764507176478685],[103.12771800707063,0.32606679520131093],[103.13321081978808,0.3324837260274175]]]]},"properties":{"Id":0,"Persil":"46-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '46-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.13150092771065, 0.3324837260274175, 103.13912120880528, 0.34087058638017415,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.13912120880528,0.33938852684789356],[103.13741465921547,0.34087058638017415],[103.13160190550748,0.3340870974505423],[103.13150092771065,0.33396869925867495],[103.13321081978808,0.3324837260274175],[103.13912120880528,0.33938852684789356]]]]},"properties":{"Id":0,"Persil":"46-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '40-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1461096589106, 0.30621782756451704, 103.15248275739911, 0.3126832204975958,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15248275739911,0.30958940399800206],[103.14905718083777,0.3126832204975958],[103.1461096589106,0.3092435651563368],[103.14959356317534,0.30621782756451704],[103.15248275739911,0.30958940399800206]]]]},"properties":{"Id":0,"Persil":"40-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '39-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15636428652759, 0.311004492853714, 103.16075221681103, 0.31515812645196944,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16075221681103,0.3120248138524516],[103.15721193627681,0.31515812645196944],[103.15636428652759,0.3141441097470448],[103.15989125032183,0.311004492853714],[103.16075221681103,0.3120248138524516]]]]},"properties":{"Id":0,"Persil":"39-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '40-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15289215884873, 0.3141441097470448, 103.15721193627681, 0.3182590364732543,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15721193627681,0.31515812645196944],[103.15370825108396,0.3182590364732543],[103.15289215884873,0.3172348989499676],[103.15636428652759,0.3141441097470448],[103.15721193627681,0.31515812645196944]]]]},"properties":{"Id":0,"Persil":"40-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '39-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 2,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15550773413375, 0.31002801952581505, 103.15989125032183, 0.3141441097470448,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15989125032183,0.311004492853714],[103.1563642865276,0.3141441097470448],[103.15550773413375,0.31311944400859193],[103.15906728261845,0.31002801952581505],[103.15989125032183,0.311004492853714]]]]},"properties":{"Id":0,"Persil":"39-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '40-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 2,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15202380629091, 0.31311944400859193, 103.1563642865276, 0.3172348989499676,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1563642865276,0.3141441097470448],[103.15289215884873,0.3172348989499676],[103.15202380629091,0.31614517948441334],[103.15550773413375,0.31311944400859193],[103.1563642865276,0.3141441097470448]]]]},"properties":{"Id":0,"Persil":"40-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '36-11', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16745374094948, 0.3012988289756523, 103.17499576007584, 0.30956963156575645,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16745374094948,0.3027444261391349],[103.16911821697961,0.3012988289756523],[103.17499576007584,0.30823238628684263],[103.17345603058453,0.30956963156575645],[103.16745374094948,0.3027444261391349]]]]},"properties":{"Id":0,"Persil":"36-11","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '36-12', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15991530054335, 0.29555412349300353, 103.16350636919051, 0.2991681571814677,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16350636919051,0.2973953505150872],[103.161506678213,0.2991681571814677],[103.15991530054335,0.2972534194239906],[103.16187187756181,0.29555412349300353],[103.16350636919051,0.2973953505150872]]]]},"properties":{"Id":0,"Persil":"36-12","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '36-12', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 2,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16187187756181, 0.2943653145368522, 103.16482115222107, 0.2973953505150872,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16187187756181,0.29555412349300353],[103.16324067473515,0.2943653145368522],[103.16482115222107,0.2962297399115781],[103.16350636919051,0.2973953505150872],[103.16187187756181,0.29555412349300353]]]]},"properties":{"Id":0,"Persil":"36-12","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '39-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14959356317536, 0.3030583279244388, 103.15452099279001, 0.3078536386207027,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15452099279001,0.30459839864033317],[103.15099533459102,0.3078536386207027],[103.14959356317536,0.3062178275645339],[103.15323146822932,0.3030583279244388],[103.15452099279001,0.30459839864033317]]]]},"properties":{"Id":0,"Persil":"39-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 2,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19453220004615, 0.29898515700839573, 103.19742745388702, 0.30199436826878523,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19742745388702,0.30117518329553755],[103.19649673650167,0.30199436826878523],[103.19453220004615,0.299751513952582],[103.1954008749449,0.29898515700839573],[103.19726773077934,0.30100257339346204],[103.19742745388702,0.30117518329553755]]]]},"properties":{"Id":0,"Persil":"31-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 3,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19289809254849, 0.299751513952582, 103.19649673650167, 0.3034618961391767,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19649673650167,0.3019943682687684],[103.19482940133938,0.3034618961391767],[103.19458369020626,0.30319010906102034],[103.19289809254849,0.30119314381698187],[103.19453220004615,0.299751513952582],[103.19649673650167,0.3019943682687684]]]]},"properties":{"Id":0,"Persil":"31-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 4,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1924598001753, 0.29661321571355503, 103.1954008749449, 0.2997515139525821,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1954008749449,0.29898515700839584],[103.19453220004615,0.2997515139525821],[103.1924598001753,0.29735479648395274],[103.19326003741577,0.29661321571355503],[103.19432771577911,0.297825449893536],[103.1954008749449,0.29898515700839584]]]]},"properties":{"Id":0,"Persil":"31-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '31-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 5,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.19034128742024, 0.2942089468684941, 103.19326003741577, 0.29735479648395274,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19326003741577,0.29661321571355503],[103.1924598001753,0.29735479648395274],[103.19034128742024,0.2949047548722822],[103.1906788743309,0.2946115568369309],[103.19114243742541,0.2942089468684941],[103.19162254363816,0.29475401974089877],[103.19326003741577,0.29661321571355503]]]]},"properties":{"Id":0,"Persil":"31-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '32-13', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16875175324081, 0.2770640838315647, 103.17452951686255, 0.2827042003014334,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.17452951686255,0.27954649115577507],[103.17081165394538,0.2827042003014334],[103.17057811104965,0.28244065871484386],[103.16875175324081,0.2803797065305847],[103.17234957375986,0.2770640838315647],[103.17452951686255,0.27954649115577507]]]]},"properties":{"Id":0,"Persil":"32-13","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '35-13', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15945478905913, 0.2867326282078346, 103.16393927202063, 0.2910909169574072,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16289111656249,0.2867326282078346],[103.16393927202063,0.28795575564950093],[103.16056353702426,0.2910909169574072],[103.15945478905913,0.2897348141157782],[103.16099312507522,0.2881150009344767],[103.16123865785147,0.28841908966398544],[103.16289111656249,0.2867326282078346]]]]},"properties":{"Id":0,"Persil":"35-13","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '36-13', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15843849750374, 0.2925474604592638, 103.1632406747351, 0.29725737022625665,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16175440363111,0.2925474604592638],[103.1632406747351,0.2943653145368522],[103.16098793964106,0.29632182806163365],[103.15991530054335,0.2972534194239906],[103.15991075156748,0.29725737022625665],[103.15843849750374,0.29549860200160766],[103.16175440363111,0.2925474604592638]]]]},"properties":{"Id":0,"Persil":"36-13","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '38-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15906728261848, 0.3074044368229527, 103.1633415357107, 0.3115515801437046,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1633415357107,0.30891456014988944],[103.16035289319868,0.3115515801437046],[103.15906728261848,0.3100280195258151],[103.16208813282238,0.3074044368229527],[103.1633415357107,0.30891456014988944]]]]},"properties":{"Id":0,"Persil":"38-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '39-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 3,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15721193627681, 0.3136164897161797, 103.16299746995324, 0.3200931462111965,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16299746995324,0.3186527560124282],[103.161338952116,0.3200931462111965],[103.16121363064083,0.31994523960603255],[103.15721193627681,0.315158126452003],[103.1589538093374,0.3136164897161797],[103.16299746995324,0.3186527560124282]]]]},"properties":{"Id":0,"Persil":"39-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '40-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14388244872, 0.3032167714013348, 103.14826388620736, 0.30788943403167823,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.14826388620736,0.30464701877381817],[103.1449843042296,0.30788943403167823],[103.14388244872,0.306556836967096],[103.14693730074956,0.3033476604087485],[103.14705319172971,0.3032167714013348],[103.14826388620736,0.30464701877381817]]]]},"properties":{"Id":0,"Persil":"40-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '41-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15022306441278, 0.31614517948441334, 103.1576929754801, 0.32459874330364474,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15022306441278,0.3177166905088819],[103.15202380629091,0.31614517948441334],[103.1576929754801,0.3232595947317388],[103.15615102068853,0.32459874330364474],[103.15022306441278,0.3177166905088819]]]]},"properties":{"Id":0,"Persil":"41-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '41-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.14437572433185, 0.30924356515633683, 103.15202380629091, 0.3177166905088819,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.14437572433185,0.3107494658143767],[103.14610965891063,0.30924356515633683],[103.15202380629091,0.31614517948441334],[103.15022306441278,0.3177166905088819],[103.14437572433185,0.3107494658143767]]]]},"properties":{"Id":0,"Persil":"41-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '42-12', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.1407515436857, 0.3124050278464407, 103.14832915614782, 0.3206907491457213,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1407515436857,0.31399605707011663],[103.1424694612169,0.3124050278464407],[103.14832915614782,0.31936950413099213],[103.14679966469676,0.3206907491457213],[103.1407515436857,0.31399605707011663]]]]},"properties":{"Id":0,"Persil":"42-12","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '42-13', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.13880605371668, 0.3119196085701657, 103.1424694612169, 0.3154555069610401,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.1420534948911,0.3119196085701657],[103.1424694612169,0.3124050278464407],[103.13917569578274,0.3154555069610401],[103.13908295596276,0.3153461492540183],[103.13880605371668,0.31501962953347273],[103.1420534948911,0.3119196085701657]]]]},"properties":{"Id":0,"Persil":"42-13","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '29-09', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.20327802749347, 0.2945369476686777, 103.2061083695169, 0.2972456551633426,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.2061083695169,0.2956991962779671],[103.20431328168738,0.2972456551633426],[103.20327802749347,0.2960459982643041],[103.20508073034347,0.2945369476686777],[103.2061083695169,0.2956991962779671]]]]},"properties":{"Id":0,"Persil":"29-09","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '35-13', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 2,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16099312507522, 0.28640153208828595, 103.16289111656249, 0.28841908966398544,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16289111656249,0.2867326282078346],[103.16123865785147,0.28841908966398544],[103.16099312507522,0.2881150009344767],[103.1623788895366,0.2866558370853328],[103.16260738452159,0.28640153208828595],[103.16289111656249,0.2867326282078346]]]]},"properties":{"Id":0,"Persil":"35-13","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '41-11', '0', 'Belum Ditanam', NULL,
  NULL, NULL, NULL, '', 2,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.15223814666555, 0.3223263015352066, 103.15615102068855, 0.3263022405707582,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.15419362382896,0.3223263015352066],[103.15615102068855,0.3245987433036615],[103.15418953434546,0.3263022405707582],[103.15223814666555,0.3239937745784112],[103.15419362382896,0.3223263015352066]]]]},"properties":{"Id":0,"Persil":"41-11","Keterangan":"Belum Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '41-10', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.16021120160575, 0.33038357450922823, 103.16362710308388, 0.3333663118834185,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.16358684072718,0.33038357450922823],[103.16362710308388,0.3304305601849141],[103.16024671920121,0.3333663118834185],[103.16021120160575,0.33332600016830344],[103.16358684072718,0.33038357450922823]]]]},"properties":{"Id":0,"Persil":"41-10","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '32-11', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17927266283802, 0.28933728011922233, 103.18290437652355, 0.29251481220607944,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18290437652355,0.28935343577190786],[103.17930306346229,0.29251481220607944],[103.17927266283802,0.2924796292821284],[103.18289073971435,0.28933728011922233],[103.18290437652355,0.28935343577190786]]]]},"properties":{"Id":0,"Persil":"32-11","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', '32-12', '0', 'Sudah Ditanam', NULL,
  NULL, NULL, NULL, '', 1,
  NULL, NULL, NULL, TRUE, TRUE, FALSE,
  103.17922901123835, 0.2893106843315888, 103.18289073971435, 0.2924796292821284,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.18286829049838,0.2893106843315888],[103.18289073971435,0.28933728011922233],[103.17927266283802,0.2924796292821284],[103.17922901123835,0.29242869065757937],[103.18286829049838,0.2893106843315888]]]]},"properties":{"Id":0,"Persil":"32-12","Keterangan":"Sudah Ditanam","HGU":"1693","layer":"Data_Tanam_HGU_Sawit","path":"D:\\Data\\shp\\shp legal\\Data SHP PT GHS\\Data_Tanam_HGU_Sawit.shp"}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

INSERT INTO "MstPersilGeom" (
  "Sumber", "KodePersil", "PersilId", "NamaPersil", "Komoditas",
  "KodeWilayah", "KodeAfdeling", "KodeDivisi", "KodeBlok", "BlokSeq",
  "JenisLahan", "LuasHa", "StatusLahan", "Aktif", "GeomValid", "PerluDiperbaiki",
  "BboxWest", "BboxSouth", "BboxEast", "BboxNorth", "GeoJson"
) VALUES (
  'GHS', 'BELUM-BERKODE-0366', NULL, NULL, NULL,
  NULL, NULL, NULL, '', 0,
  NULL, NULL, NULL, TRUE, TRUE, TRUE,
  103.18489702682287, 0.287462640169827, 103.19114243742538, 0.29461155683689716,
  '{"type":"Feature","geometry":{"type":"MultiPolygon","coordinates":[[[[103.19114243742538,0.2942089468684435],[103.1906788743309,0.29461155683689716],[103.18520225064512,0.2879355410286237],[103.18489702682287,0.2875947864608192],[103.18504917833745,0.287462640169827],[103.18644259403317,0.28904092923280994],[103.18808574907858,0.29090655899365986],[103.19113607437887,0.29420172279360374],[103.19114243742538,0.2942089468684435]]]]},"properties":{}}'::jsonb
) ON CONFLICT ("Kunci") DO UPDATE SET
  "BboxWest" = EXCLUDED."BboxWest",
  "BboxSouth" = EXCLUDED."BboxSouth",
  "BboxEast" = EXCLUDED."BboxEast",
  "BboxNorth" = EXCLUDED."BboxNorth",
  "GeoJson" = EXCLUDED."GeoJson",
  "Aktif" = EXCLUDED."Aktif",
  "GeomValid" = EXCLUDED."GeomValid",
  "PerluDiperbaiki" = EXCLUDED."PerluDiperbaiki",
  "UpdatedAt" = NOW();

COMMIT;

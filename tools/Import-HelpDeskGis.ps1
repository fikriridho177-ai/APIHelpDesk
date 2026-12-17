param(
    [Parameter(Mandatory)] [string] $SourceService,
    [Parameter(Mandatory)] [string] $HelpDeskService,
    [Parameter(Mandatory)] [string] $BackupDirectory,
    [string] $SourceRasterRoot,
    [string] $HelpDeskRasterRoot,
    [string] $PostgresBin
)

$ErrorActionPreference = 'Stop'
$psql = if ($PostgresBin) { Join-Path $PostgresBin 'psql.exe' } else { 'psql' }
$pgDump = if ($PostgresBin) { Join-Path $PostgresBin 'pg_dump.exe' } else { 'pg_dump' }
$schema = (Resolve-Path (Join-Path $PSScriptRoot '../sql/2026-12-14-helpdesk-gis.sql')).Path

function Invoke-Pg([string] $Service, [string] $Program, [string[]] $Arguments, [switch] $ReadOnly) {
    $oldService = $env:PGSERVICE
    $oldOptions = $env:PGOPTIONS
    try {
        $env:PGSERVICE = $Service
        if ($ReadOnly) { $env:PGOPTIONS = "$oldOptions -c default_transaction_read_only=on".Trim() }
        & $Program @Arguments
        if ($LASTEXITCODE -ne 0) { throw "PostgreSQL exited with code $LASTEXITCODE." }
    } finally {
        $env:PGSERVICE = $oldService
        $env:PGOPTIONS = $oldOptions
    }
}

function Sql-Path([string] $Path) {
    $escaped = $Path.Replace('\', '/').Replace("'", "''")
    return "'$escaped'"
}

$identity = "SELECT current_database() || '|' || inet_server_addr()::text || '|' || inet_server_port()"
$sourceIdentity = Invoke-Pg $SourceService $psql @('-XAtw', '-v', 'ON_ERROR_STOP=1', '-c', $identity) -ReadOnly
$targetIdentity = Invoke-Pg $HelpDeskService $psql @('-XAtw', '-v', 'ON_ERROR_STOP=1', '-c', $identity)
if (!$sourceIdentity -or !$targetIdentity -or $SourceService -eq $HelpDeskService -or $sourceIdentity -eq $targetIdentity) {
    throw 'Source and HelpDesk must be separate PostgreSQL databases.'
}

$extension = Invoke-Pg $HelpDeskService $psql @('-XAtw', '-v', 'ON_ERROR_STOP=1', '-c',
    "SELECT name FROM pg_available_extensions WHERE name = 'postgis'")
if ($extension -ne 'postgis') { throw 'PostGIS must be available on the HelpDesk database server.' }

$backup = [IO.Path]::GetFullPath($BackupDirectory)
if (Test-Path -LiteralPath $backup) { throw 'Choose a new backup directory for this import.' }
[void] (New-Item -ItemType Directory -Path $backup)
$catalog = Join-Path $backup 'layers.csv'
$inventory = Join-Path $backup 'inventory.csv'
$catalogSql = @'
SELECT id, name, coalesce(description, '') AS description, layer_type::text, source_type::text, coalesce(storage_metadata, '{}'::jsonb) AS storage_metadata, geometry_type, coalesce(feature_count, 0) AS feature_count, coalesce(style_json, '{}'::jsonb) AS style_json, is_visible, default_visible, group_name, sort_order, created_at, updated_at, encode(ST_AsEWKB(bbox), 'hex') AS bbox, state::text, table_name FROM app.layers WHERE state = 'READY' AND is_visible AND (layer_type = 'VECTOR' OR (layer_type = 'RASTER' AND storage_metadata->>'managedBy' = 'portal-raster-v1' AND storage_metadata->'raster'->>'stage' = 'READY')) ORDER BY id
'@
$catalogSql = $catalogSql.Trim()
$copyOptions = 'WITH (FORMAT csv, HEADER true, ENCODING ''UTF8'')'
Invoke-Pg $SourceService $psql @('-Xqw', '-v', 'ON_ERROR_STOP=1', '-c',
    "\copy ($catalogSql) TO $(Sql-Path $inventory) $copyOptions") -ReadOnly
$initial = @(Import-Csv -LiteralPath $inventory -Encoding UTF8)
if (!$initial.Count) { throw 'No published, visible source layers were found.' }

$sourceCommands = @('BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY;',
    "\copy ($catalogSql) TO $(Sql-Path $catalog) $copyOptions")
$vectors = @($initial | Where-Object layer_type -eq 'VECTOR')
foreach ($layer in $vectors) {
    $id = [guid]::Parse($layer.id).ToString('D')
    if ($layer.table_name -cnotmatch '^layer_[0-9a-f]{32}$') { throw "Invalid source table for layer $id." }
    $table = $layer.table_name
    $features = Join-Path $backup "$id.csv"
    $sourceCommands += "\copy (SELECT '$id'::uuid AS layer_id, feature_id, properties, encode(ST_AsEWKB(geom), 'hex') AS geom FROM gis.`"$table`" ORDER BY feature_id) TO $(Sql-Path $features) $copyOptions"
}
$sourceCommands += 'COMMIT;'
$exportScript = Join-Path $backup 'export.psql'
[IO.File]::WriteAllLines($exportScript, $sourceCommands)
Invoke-Pg $SourceService $psql @('-Xqw', '-v', 'ON_ERROR_STOP=1', '-f', $exportScript) -ReadOnly
$layers = @(Import-Csv -LiteralPath $catalog -Encoding UTF8)
if (Compare-Object @($initial | ForEach-Object {"$($_.id)|$($_.table_name)|$($_.layer_type)"}) @($layers | ForEach-Object {"$($_.id)|$($_.table_name)|$($_.layer_type)"})) {
    throw 'The source catalog changed during inventory. Restart with a new backup directory.'
}

Invoke-Pg $HelpDeskService $pgDump @('-w', '-Fc', '-f', (Join-Path $backup 'helpdesk-before.dump'))

$rasterManifest = foreach ($layer in $layers | Where-Object layer_type -eq 'RASTER') {
    if (!$SourceRasterRoot -or !$HelpDeskRasterRoot) { throw 'Both raster roots are required for visible raster layers.' }
    $id = [guid]::Parse($layer.id).ToString('D')
    $metadata = $layer.storage_metadata | ConvertFrom-Json
    $artifact = [guid]::Parse($metadata.raster.artifactId).ToString('D')
    $relativeRoot = "rasters/$id/$artifact/tiles"
    $sourcePath = (Resolve-Path -LiteralPath (Join-Path $SourceRasterRoot $relativeRoot)).Path
    $targetPath = [IO.Path]::GetFullPath((Join-Path $HelpDeskRasterRoot $relativeRoot))
    if ($sourcePath -eq $targetPath) { throw 'Raster source and target must be separate directories.' }
    $tiles = @(Get-ChildItem -LiteralPath $sourcePath -File -Recurse -Filter '*.png')
    if (!$tiles.Count) { throw "No raster tiles exist for layer $id." }
    foreach ($tile in $tiles) {
        $relative = $tile.FullName.Substring($sourcePath.Length + 1).Replace('\', '/')
        if ($relative -cnotmatch '^\d+/\d+/\d+\.png$' -or ($tile.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Unexpected tile path for layer $id."
        }
        $sourceHash = (Get-FileHash -LiteralPath $tile.FullName -Algorithm SHA256).Hash
        foreach ($root in @($backup, $HelpDeskRasterRoot)) {
            $destination = Join-Path $root "$relativeRoot/$relative"
            [void] (New-Item -ItemType Directory -Force -Path (Split-Path -Parent $destination))
            if (!(Test-Path -LiteralPath $destination)) { [IO.File]::Copy($tile.FullName, $destination) }
            if ((Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash -ne $sourceHash) {
                throw "Raster differs at $relativeRoot/$relative."
            }
        }
        [pscustomobject]@{ Path = "$relativeRoot/$relative"; SHA256 = $sourceHash }
    }
}
$rasterManifest | Export-Csv -LiteralPath (Join-Path $backup 'raster-sha256.csv') -NoTypeInformation

$import = @('BEGIN;', "\i $(Sql-Path $schema)", @'
CREATE TEMP TABLE staged_layers (LIKE helpdesk_gis.layers INCLUDING DEFAULTS);
ALTER TABLE staged_layers ADD COLUMN table_name text;
CREATE TEMP TABLE staged_features (LIKE helpdesk_gis.features INCLUDING DEFAULTS);
'@, "\copy staged_layers FROM $(Sql-Path $catalog) $copyOptions")
foreach ($layer in $vectors) {
    $features = Join-Path $backup "$($layer.id).csv"
    $import += "\copy staged_features FROM $(Sql-Path $features) $copyOptions"
}
$import += @'
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM helpdesk_gis.layers l JOIN staged_layers s USING (id)) THEN
        RAISE EXCEPTION 'A target layer already exists. Existing or edited HelpDesk data will not be overwritten.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM staged_layers l LEFT JOIN (
            SELECT layer_id, count(*) AS count FROM staged_features GROUP BY layer_id
        ) f ON f.layer_id = l.id
        WHERE l.layer_type = 'VECTOR' AND l.feature_count <> coalesce(f.count, 0)
    ) THEN
        RAISE EXCEPTION 'Source catalog and exported feature counts differ.';
    END IF;
END $$;
ALTER TABLE staged_layers DROP COLUMN table_name;
INSERT INTO helpdesk_gis.layers SELECT * FROM staged_layers;
INSERT INTO helpdesk_gis.features SELECT * FROM staged_features;
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM staged_features s
        LEFT JOIN helpdesk_gis.features f USING (layer_id, feature_id)
        WHERE f.feature_id IS NULL OR s.properties IS DISTINCT FROM f.properties
            OR ST_AsEWKB(s.geom) IS DISTINCT FROM ST_AsEWKB(f.geom)
    ) OR EXISTS (
        SELECT 1 FROM staged_layers s LEFT JOIN helpdesk_gis.layers l USING (id)
        WHERE l.id IS NULL OR to_jsonb(s) IS DISTINCT FROM to_jsonb(l)
    ) THEN
        RAISE EXCEPTION 'Post-import geometry, attributes or catalog metadata differ.';
    END IF;
END $$;
SELECT l.id, l.name, l.layer_type, count(f.feature_id) AS imported_features,
       count(*) FILTER (WHERE f.geom IS NOT NULL AND NOT ST_IsValid(f.geom)) AS invalid_geometries
FROM staged_layers l LEFT JOIN helpdesk_gis.features f ON f.layer_id = l.id
GROUP BY l.id, l.name, l.layer_type ORDER BY l.name;
COMMIT;
'@
$importScript = Join-Path $backup 'import.psql'
[IO.File]::WriteAllLines($importScript, $import)
Invoke-Pg $HelpDeskService $psql @('-Xw', '-v', 'ON_ERROR_STOP=1', '-f', $importScript) |
    Tee-Object -FilePath (Join-Path $backup 'validation.txt')

\set ON_ERROR_STOP on
SELECT current_database() AS database_name;
SELECT extversion FROM pg_extension WHERE extname = 'postgis';
SELECT to_regclass('app.layers') AS webgis_catalog,
       to_regclass('public."MstPersil"') AS helpdesk_persil;
SELECT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'postgis') AS has_postgis \gset
\if :has_postgis
SELECT f_table_schema, f_table_name, f_geometry_column, type, srid
FROM geometry_columns
WHERE f_table_schema NOT IN ('pg_catalog', 'information_schema')
ORDER BY f_table_schema, f_table_name, f_geometry_column;
\else
DO $$ BEGIN RAISE EXCEPTION 'PostGIS is required in the development database'; END $$;
\endif

BEGIN;
CREATE TEMP TABLE persil_source (
    company text PRIMARY KEY,
    sha256 text NOT NULL,
    source_srid integer NOT NULL,
    collection json NOT NULL
) ON COMMIT DROP;
INSERT INTO pg_temp.persil_source VALUES
/* source rows */;

CREATE TEMP TABLE persil_candidate (
    internal_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company text NOT NULL,
    source_ordinal bigint NOT NULL,
    raw_feature json NOT NULL,
    code text,
    geom geometry,
    geometry_issue text,
    issue_at geometry,
    UNIQUE (company, source_ordinal)
) ON COMMIT DROP;

INSERT INTO pg_temp.persil_candidate (company, source_ordinal, raw_feature, code)
SELECT company, ordinal, feature,
       NULLIF(upper(regexp_replace(feature->'properties'->>'Persil',
                                   '^[[:space:]]+|[[:space:]]+$', '', 'g')), '')
FROM pg_temp.persil_source
CROSS JOIN LATERAL json_array_elements(collection->'features') WITH ORDINALITY AS f(feature, ordinal)
ORDER BY company, ordinal;

DO $validate$
DECLARE
    candidate record;
    parsed geometry;
    detail record;
    issue text;
    issue_location geometry;
    fragment json;
BEGIN
    FOR candidate IN
        SELECT c.*, s.source_srid FROM pg_temp.persil_candidate c
        JOIN pg_temp.persil_source s USING (company)
    LOOP
        parsed := NULL;
        issue := NULL;
        issue_location := NULL;
        fragment := candidate.raw_feature->'geometry';

        BEGIN
            IF candidate.raw_feature->>'type' IS DISTINCT FROM 'Feature' THEN
                issue := 'Expected a GeoJSON Feature';
            ELSIF fragment IS NULL OR json_typeof(fragment) = 'null' THEN
                issue := 'Empty geometry';
            ELSIF COALESCE(fragment->>'type', '') NOT IN ('Polygon', 'MultiPolygon') THEN
                issue := 'Expected Polygon or MultiPolygon';
            ELSIF NOT COALESCE(fragment->>'coordinates' ~ '[0-9]', false) THEN
                issue := 'Empty or malformed coordinates';
            ELSE
                parsed := ST_SetSRID(ST_GeomFromGeoJSON(fragment), candidate.source_srid);
                IF parsed IS NULL OR ST_IsEmpty(parsed) THEN
                    issue := 'Empty geometry';
                ELSE
                    SELECT * INTO detail FROM ST_IsValidDetail(parsed, 0);
                    IF NOT detail.valid THEN
                        issue := detail.reason;
                        issue_location := detail.location;
                    ELSE
                        parsed := ST_Multi(ST_Transform(parsed, 4326));
                        SELECT * INTO detail FROM ST_IsValidDetail(parsed, 0);
                        IF NOT detail.valid THEN
                            issue := 'After transform: ' || detail.reason;
                            issue_location := detail.location;
                        ELSIF NOT (parsed @ ST_MakeEnvelope(-180, -90, 180, 90, 4326)) THEN
                            issue := 'Coordinates outside longitude/latitude range';
                        END IF;
                    END IF;
                END IF;
            END IF;
        EXCEPTION WHEN data_exception OR internal_error THEN
            issue := SQLSTATE || ': ' || SQLERRM;
        END;

        UPDATE pg_temp.persil_candidate
        SET geom = CASE WHEN issue IS NULL THEN parsed END,
            geometry_issue = issue, issue_at = issue_location
        WHERE internal_id = candidate.internal_id;
    END LOOP;
END
$validate$;

SELECT s.company, s.sha256, s.source_srid, count(c.internal_id) AS features,
       count(*) FILTER (WHERE c.geometry_issue IS NOT NULL) AS geometry_issues,
       count(c.internal_id) FILTER (WHERE c.code IS NULL) AS missing_codes,
       ST_Extent(c.geom) AS extent_4326
FROM pg_temp.persil_source s LEFT JOIN pg_temp.persil_candidate c USING (company)
GROUP BY s.company, s.sha256, s.source_srid ORDER BY s.company;

SELECT company, source_ordinal, internal_id, code, geometry_issue,
       ST_AsEWKT(issue_at) AS issue_location
FROM pg_temp.persil_candidate
WHERE geometry_issue IS NOT NULL OR code IS NULL
ORDER BY company, source_ordinal;

SELECT company, code, count(*) AS occurrences, array_agg(source_ordinal ORDER BY source_ordinal) AS feature_ordinals
FROM pg_temp.persil_candidate WHERE code IS NOT NULL
GROUP BY company, code HAVING count(*) > 1 ORDER BY company, code;

SELECT code, array_agg(DISTINCT company ORDER BY company) AS companies
FROM pg_temp.persil_candidate WHERE code IS NOT NULL
GROUP BY code HAVING count(DISTINCT company) > 1 ORDER BY code;

ROLLBACK;

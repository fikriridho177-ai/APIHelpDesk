-- PostgreSQL MyHelpdesk. Kode seperti RSUP_KELAPA mempunyai 11 karakter.
BEGIN;
SET LOCAL search_path = public, pg_catalog;

DO $$
DECLARE
    batas integer;
    tipe text;
    definisi text;
    daftar_kolom text;
    nama text;
    ddl text;
    hak record;
    views text[] := ARRAY[]::text[];
    definitions text[] := ARRAY[]::text[];
    view_metadata text[] := ARRAY[]::text[];
    grants text[] := ARRAY[]::text[];
    v record;
    kolom record;
    i integer;
BEGIN
    SELECT character_maximum_length, data_type INTO batas, tipe
    FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'TrnSnsHeader' AND column_name = 'PersilSumber';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Kolom public."TrnSnsHeader"."PersilSumber" tidak ditemukan. Periksa database tujuan.';
    END IF;
    IF tipe = 'text' OR (tipe = 'character varying' AND (batas IS NULL OR batas >= 20)) THEN
        RETURN;
    END IF;
    IF tipe <> 'character varying' THEN
        RAISE EXCEPTION 'Tipe kolom PersilSumber tidak sesuai migrasi ini: %', tipe;
    END IF;

    -- Temukan view yang memakai kolom ini dan seluruh view yang bergantung padanya.
    -- Urutan dari sumber ke turunan dipakai kembali saat membuat view.
    FOR v IN
        WITH RECURSIVE dependensi(oid, jalur) AS (
            SELECT sumber, ARRAY[sumber]
            FROM (SELECT 'public."TrnSnsHeader"'::regclass::oid AS sumber) akar
            UNION
            SELECT turunan.oid, sumber.jalur || turunan.oid
            FROM dependensi sumber
            JOIN pg_depend d ON d.refobjid = sumber.oid
                AND d.refclassid = 'pg_class'::regclass
                AND d.classid = 'pg_rewrite'::regclass AND d.deptype = 'n'
            JOIN pg_rewrite r ON r.oid = d.objid AND r.rulename = '_RETURN'
            JOIN pg_class turunan ON turunan.oid = r.ev_class
                AND turunan.relkind = 'v' AND NOT (turunan.oid = ANY(sumber.jalur))
            WHERE cardinality(sumber.jalur) > 1 OR d.refobjsubid = (
                SELECT attnum FROM pg_attribute
                WHERE attrelid = sumber.oid AND attname = 'PersilSumber' AND NOT attisdropped
            )
        )
        SELECT c.oid, c.relname, n.nspname, pg_get_userbyid(c.relowner) AS owner_name, c.relacl,
               c.reloptions, obj_description(c.oid, 'pg_class') AS view_comment
        FROM (
            SELECT oid, max(cardinality(jalur)) AS tingkat
            FROM dependensi WHERE cardinality(jalur) > 1 GROUP BY oid
        ) urutan
        JOIN pg_class c ON c.oid = urutan.oid
        JOIN pg_namespace n ON n.oid = c.relnamespace
        ORDER BY urutan.tingkat, n.nspname, c.relname
    LOOP
        IF EXISTS (SELECT 1 FROM pg_attribute a WHERE a.attrelid = v.oid AND a.attacl IS NOT NULL) THEN
            RAISE EXCEPTION 'View % memakai hak akses per kolom. Simpan dan pulihkan hak itu sebelum mengubah tipe.', v.relname;
        END IF;
        IF EXISTS (SELECT 1 FROM pg_trigger WHERE tgrelid = v.oid)
            OR EXISTS (SELECT 1 FROM pg_rewrite WHERE ev_class = v.oid AND rulename <> '_RETURN')
            OR EXISTS (SELECT 1 FROM pg_attrdef WHERE adrelid = v.oid)
        THEN
            RAISE EXCEPTION 'View %.% memiliki trigger, rule tambahan, atau nilai default.', v.nspname, v.relname;
        END IF;
        nama := format('%I.%I', v.nspname, v.relname);
        definisi := pg_get_viewdef(v.oid, false);
        SELECT string_agg(quote_ident(attname), ', ' ORDER BY attnum)
        INTO daftar_kolom FROM pg_attribute WHERE attrelid = v.oid AND attnum > 0 AND NOT attisdropped;
        views := array_append(views, nama);
        SELECT string_agg(format('%I = %L', option_name, option_value), ', ')
        INTO ddl FROM pg_options_to_table(v.reloptions);
        definitions := array_append(definitions,
            format('CREATE VIEW %s (%s)%s AS %s', nama, daftar_kolom,
                CASE WHEN ddl IS NULL THEN '' ELSE ' WITH (' || ddl || ')' END, definisi));
        view_metadata := array_append(view_metadata, format('ALTER VIEW %s OWNER TO %I', nama, v.owner_name));
        IF v.view_comment IS NOT NULL THEN
            view_metadata := array_append(view_metadata, format('COMMENT ON VIEW %s IS %L', nama, v.view_comment));
        END IF;
        FOR kolom IN
            SELECT attname, col_description(v.oid, attnum) AS komentar
            FROM pg_attribute
            WHERE attrelid = v.oid AND attnum > 0 AND NOT attisdropped
              AND col_description(v.oid, attnum) IS NOT NULL
        LOOP
            view_metadata := array_append(view_metadata,
                format('COMMENT ON COLUMN %s.%I IS %L', nama, kolom.attname, kolom.komentar));
        END LOOP;
        IF v.relacl IS NOT NULL THEN
            FOR hak IN SELECT * FROM aclexplode(v.relacl) LOOP
                grants := array_append(grants, format('GRANT %s ON %s TO %s%s',
                    hak.privilege_type, nama,
                    CASE WHEN hak.grantee = 0 THEN 'PUBLIC' ELSE quote_ident(pg_get_userbyid(hak.grantee)) END,
                    CASE WHEN hak.is_grantable THEN ' WITH GRANT OPTION' ELSE '' END));
            END LOOP;
        END IF;
    END LOOP;

    IF cardinality(views) > 0 THEN
        EXECUTE 'DROP VIEW ' || array_to_string(views, ', ');
    END IF;
    ALTER TABLE public."TrnSnsHeader" ALTER COLUMN "PersilSumber" TYPE varchar(20);
    FOR i IN 1..cardinality(definitions) LOOP
        EXECUTE definitions[i];
    END LOOP;
    FOREACH ddl IN ARRAY view_metadata LOOP EXECUTE ddl; END LOOP;
    -- Hilangkan hak default yang mungkin diberikan ketika view dibuat ulang.
    FOREACH nama IN ARRAY views LOOP
        FOR hak IN
            SELECT DISTINCT acl.grantee
            FROM pg_class c CROSS JOIN LATERAL aclexplode(c.relacl) acl
            WHERE c.oid = nama::regclass AND acl.grantee <> c.relowner
        LOOP
            EXECUTE format('REVOKE ALL ON %s FROM %s', nama,
                CASE WHEN hak.grantee = 0 THEN 'PUBLIC' ELSE quote_ident(pg_get_userbyid(hak.grantee)) END);
        END LOOP;
    END LOOP;
    FOREACH ddl IN ARRAY grants LOOP EXECUTE ddl; END LOOP;
END $$;

COMMIT;

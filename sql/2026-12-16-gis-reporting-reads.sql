BEGIN;

CREATE OR REPLACE FUNCTION public.fn_lyn_trim_whitespace(value text)
RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
AS $trim$
    SELECT btrim(value, U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000')
$trim$;

-- Read model for service statistics. Date columns remain indexable in the calling function.
CREATE OR REPLACE VIEW public.vw_lyn_request_statistics AS
SELECT r."Id" AS id, r."MenuId" AS menu_id, r."JenisId" AS kind_id,
       r."RequesterUserId" AS owner_id, r."RequesterDeptId" AS department,
       r."Status" AS status, r."Priority" AS priority, r."CreatedAt" AS created_at,
       r."ClosedAt" AS closed_at, r."NeededDate" AS needed_date,
       CASE r."Priority"
           WHEN 'URGENT' THEN 0 WHEN 'MENDESAK' THEN 0 WHEN 'TINGGI' THEN 1
           WHEN 'SEDANG' THEN 2 WHEN 'NORMAL' THEN 3 WHEN 'RENDAH' THEN 3 ELSE 4
       END AS priority_rank,
       r."Status" IN ('SELESAI', 'DITOLAK', 'DIBATALKAN') AS closed,
       CASE WHEN r."Status" = 'SELESAI' THEN
           extract(epoch FROM r."ClosedAt" - r."CreatedAt") / 86400
       END AS elapsed_days
FROM public."TrnLynRequest" r;

CREATE INDEX IF NOT EXISTS ix_lyn_request_report_menu_date
    ON public."TrnLynRequest" ("MenuId", "CreatedAt");
CREATE INDEX IF NOT EXISTS ix_lyn_request_report_owner_date
    ON public."TrnLynRequest" ("RequesterUserId", "CreatedAt");

-- Supports the existing filter/order on the active map without parsing geometry.
CREATE INDEX IF NOT EXISTS ix_persil_geom_active_source_code
    ON public."MstPersilGeom" ("Sumber", "KodePersil") WHERE "Aktif";

-- The application supplies the authenticated user's existing menu and department scope.
-- In dashboard mode only the aggregates and ten latest tickets leave PostgreSQL.
CREATE OR REPLACE FUNCTION public.fn_lyn_request_report(
    p_user_id integer, p_handler_menus integer[], p_all_departments boolean,
    p_departments integer[], p_menu_scope integer[], p_menus jsonb,
    p_from timestamptz, p_to timestamptz, p_kind integer, p_status text,
    p_today date, p_dashboard boolean
) RETURNS jsonb
LANGUAGE sql STABLE SECURITY INVOKER
SET timezone TO 'UTC'
AS $report$
WITH menus AS MATERIALIZED (
    SELECT * FROM jsonb_to_recordset(p_menus)
        AS m(id integer, name text, division text, queue_key integer)
), visible AS MATERIALIZED (
    SELECT stats.*, coalesce(m.division, 'Lainnya') AS division,
           coalesce(j."Name", m.name, '(layanan nonaktif)') AS kind,
           coalesce(m.queue_key, stats.menu_id) AS queue_key,
           to_char(timezone(interval '7 hours', stats.created_at), 'YYYY-MM') AS month,
           NOT stats.closed AND coalesce(stats.needed_date < p_today, false) AS overdue,
           timezone(interval '7 hours', stats.closed_at)::date AS closed_date
    FROM public.vw_lyn_request_statistics stats
    LEFT JOIN menus m ON m.id = stats.menu_id
    LEFT JOIN public."MstLynJenisPermintaan" j ON j."Id" = stats.kind_id
    CROSS JOIN LATERAL (
        SELECT public.fn_lyn_trim_whitespace(stats.department) AS dept
    ) normalized
    WHERE stats.created_at >= p_from AND stats.created_at < p_to
        AND (p_menu_scope IS NULL OR stats.menu_id = ANY(p_menu_scope))
        AND (p_kind IS NULL OR stats.kind_id = p_kind)
        AND (p_status IS NULL OR stats.status = p_status)
        AND (stats.owner_id = p_user_id OR (
            stats.menu_id = ANY(p_handler_menus) AND (
                p_all_departments OR CASE
                    WHEN normalized.dept ~ '^[+-]?[0-9]+$' THEN
                        -- Remove zero padding and bound input length before converting.
                        CASE WHEN length(ltrim(ltrim(normalized.dept, '+-'), '0')) <= 10 THEN
                            ((CASE WHEN left(normalized.dept, 1) = '-' THEN '-' ELSE '' END)
                             || coalesce(nullif(ltrim(ltrim(normalized.dept, '+-'), '0'), ''), '0'))::bigint
                                = ANY(p_departments)
                        ELSE false END
                    ELSE false END
            )
        ))
), groups AS (
    SELECT CASE grouping(division, kind, priority)
               WHEN 7 THEN 'total' WHEN 3 THEN 'division' WHEN 1 THEN 'kind' ELSE 'priority'
           END AS section,
           coalesce(division, '') AS division,
           coalesce(kind, division, priority, 'Total') AS label,
           max(id) AS latest_id, count(*)::int AS total,
           count(*) FILTER (WHERE status = 'BARU')::int AS "menungguApproval",
           count(*) FILTER (WHERE status IN ('DITERIMA', 'DIJADWALKAN'))::int AS disetujui,
           count(*) FILTER (WHERE status IN ('DIPROSES', 'MENUNGGU_INFO'))::int AS "dalamProses",
           count(*) FILTER (WHERE status = 'SELESAI')::int AS selesai,
           count(*) FILTER (WHERE status IN ('DITOLAK', 'DIBATALKAN'))::int AS "ditolakBatal",
           count(*) FILTER (WHERE overdue)::int AS terlambat,
           round(avg(elapsed_days), 1) AS "rataHariSelesai",
           round(100.0 * count(*) FILTER (
               WHERE status = 'SELESAI' AND closed_date <= needed_date
           ) / nullif(count(*) FILTER (
               WHERE status = 'SELESAI' AND closed_date IS NOT NULL AND needed_date IS NOT NULL
           ), 0), 1) AS "persenTepatWaktu"
    FROM visible
    GROUP BY GROUPING SETS ((), (division), (division, kind), (priority))
), months AS (
    SELECT month, count(*)::int AS masuk,
           count(*) FILTER (WHERE status = 'SELESAI')::int AS selesai
    FROM visible
    GROUP BY month
), statuses AS (
    SELECT status AS key, count(*)::int AS total, max(id) AS latest_id
    FROM visible
    GROUP BY status
), queue AS (
    SELECT w.id,
           row_number() OVER (
               PARTITION BY coalesce(m.queue_key, w.menu_id)
               ORDER BY w.priority_rank, w.created_at, w.id
           )::int AS position
    FROM public.vw_lyn_request_statistics w
    LEFT JOIN menus m ON m.id = w.menu_id
    WHERE w.status IN ('BARU', 'DITERIMA', 'DIJADWALKAN')
      AND coalesce(m.queue_key, w.menu_id) IN (
          SELECT queue_key FROM visible WHERE status IN ('BARU', 'DITERIMA', 'DIJADWALKAN')
      )
), report_rows AS (
    SELECT v.id, r."RequestNo" AS "requestNo", v.division AS "divisionName",
           CASE WHEN nullif(public.fn_lyn_trim_whitespace(r."OtherType"), '') IS NULL
                THEN v.kind ELSE v.kind || ': ' || r."OtherType" END AS "jenisName",
           r."Title" AS title, r."Description" AS description, r."Location" AS location,
           v.priority, v.status,
           CASE WHEN nullif(public.fn_lyn_trim_whitespace(r."RequesterName"), '') IS NULL
                THEN coalesce(u."Name", '') ELSE r."RequesterName" END AS "requesterName",
           r."RequesterPosition" AS "requesterPosition", r."RequesterDepartment" AS "requesterDepartment",
           r."RequesterCompanies" AS "requesterCompanies", r."RequesterPhone" AS "requesterPhone",
           v.created_at AS "createdAt", v.needed_date AS "neededDate", v.closed_at AS "closedAt",
           r."ScheduledAt" AS "scheduledAt", r."Assignee" AS assignee, q.position AS "queueNo",
           v.overdue AS terlambat, round(v.elapsed_days, 1) AS "hariSelesai"
    FROM visible v
    JOIN public."TrnLynRequest" r ON r."Id" = v.id
    LEFT JOIN public."UtlUser" u ON u."Id" = v.owner_id
    LEFT JOIN queue q ON q.id = v.id
), latest_ids AS (
    SELECT id, status, created_at, needed_date
    FROM visible
    ORDER BY created_at DESC, id DESC
    LIMIT 10
), latest AS (
    SELECT v.id, r."RequestNo" AS "requestNo", r."Title" AS title, v.status,
           v.created_at AS "createdAt", v.needed_date AS "neededDate"
    FROM latest_ids v
    JOIN public."TrnLynRequest" r ON r."Id" = v.id
)
SELECT jsonb_build_object(
    'total', (SELECT to_jsonb(g) - 'section' - 'latest_id' FROM groups g WHERE section = 'total'),
    'perDivisi', coalesce((SELECT jsonb_agg(to_jsonb(g) - 'section' - 'latest_id' ORDER BY latest_id DESC)
        FROM groups g WHERE section = 'division' AND NOT p_dashboard), '[]'::jsonb),
    'perJenis', coalesce((SELECT jsonb_agg(to_jsonb(g) - 'section' - 'latest_id' ORDER BY latest_id DESC)
        FROM groups g WHERE section = 'kind'), '[]'::jsonb),
    'perPrioritas', coalesce((SELECT jsonb_agg(to_jsonb(g) - 'section' - 'latest_id' ORDER BY latest_id DESC)
        FROM groups g WHERE section = 'priority' AND NOT p_dashboard), '[]'::jsonb),
    'perBulan', coalesce((SELECT jsonb_agg(to_jsonb(m) ORDER BY month) FROM months m), '[]'::jsonb),
    'statuses', CASE WHEN p_dashboard THEN coalesce((SELECT jsonb_agg(to_jsonb(s) - 'latest_id' ORDER BY latest_id DESC)
        FROM statuses s), '[]'::jsonb) ELSE '[]'::jsonb END,
    'latest', CASE WHEN p_dashboard THEN coalesce((SELECT jsonb_agg(to_jsonb(l) ORDER BY "createdAt" DESC, id DESC)
        FROM latest l), '[]'::jsonb) ELSE '[]'::jsonb END,
    'rows', CASE WHEN NOT p_dashboard THEN coalesce((SELECT jsonb_agg(to_jsonb(r) ORDER BY id DESC)
        FROM report_rows r), '[]'::jsonb) ELSE '[]'::jsonb END
);
$report$;

COMMIT;

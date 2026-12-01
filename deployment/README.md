# MyHelpDesk deployment

This deployment keeps the Backend and Frontend in separate Git repositories and supports two runtime layouts:

- Backend: `APIHelpDesk` (`https://github.com/fikriridho177-ai/APIHelpDesk.git`)
- Frontend: `MyHelpDesk` (`https://github.com/fikriridho177-ai/MyHelpDesk.git`)

For production Dokploy, create two Applications inside the `MyHelpDesk` project. Each Application reads its own repository and deploys independently:

- `MyHelpDesk Backend`: repository `APIHelpDesk`, root `Dockerfile`, container port `8080`.
- `MyHelpDesk Frontend`: repository `MyHelpDesk`, root `Dockerfile`, container port `80`.

The `deployment/docker-compose.yml` file remains the local integrated-stack fallback. It keeps `MyHelpDesk` as a Git submodule so the two repositories can still be developed together locally.

- `web`: React/Vite assets served by Nginx on the public port.
- `api`: ASP.NET Core .NET 8 service on the private Compose network.
- `/api/`: REST requests proxied from Nginx to `api:8080`.
- `/hubs/chat` and `/hubs/presence`: SignalR requests and WebSocket upgrades proxied from Nginx to `api:8080`.

In the split Dokploy layout, the Frontend embeds the public Backend URL in `VITE_API_URL` and `VITE_IOT_API_URL`. Its Nginx `BACKEND_UPSTREAM` variable is also set to the public Backend hostname so the legacy `/api/` and `/hubs/` proxy paths remain valid.

The stack does not create databases or run migrations. The API must be able to reach the existing PostgreSQL and SQL Server databases from the deployment host.

## Prerequisites

- Git.
- Docker Engine or Docker Desktop with Docker Compose v2 (`docker compose version`).
- A GitHub provider credential authorized for both repositories. The split Dokploy Applications do not require Dokploy to clone a private submodule during deployment.
- Network access from the API container to the configured databases and external ECS/weather services.
- A free public TCP port for the frontend; the default is `8080`.

## Dokploy production setup

Use the Dokploy project name `MyHelpDesk` and create the following Applications under the `production` environment:

| Application | Repository | Build | Container port | Suggested domain |
| --- | --- | --- | --- | --- |
| `MyHelpDesk Backend` | `fikriridho177-ai/APIHelpDesk` | Dockerfile `/Dockerfile` | `8080` | `api.example.com` |
| `MyHelpDesk Frontend` | `fikriridho177-ai/MyHelpDesk` | Dockerfile `/Dockerfile` | `80` | `helpdesk.example.com` |

Backend configuration:

1. Select the GitHub provider, repository `APIHelpDesk`, branch `main`, build path `/`, and Dockerfile build type.
2. Copy the existing production API environment values into the Application environment. Keep database connection strings, JWT keys, and service credentials in Dokploy only.
3. Set `Cors__Origins__0` to the exact Frontend origin, including `http://` or `https://` and any port.
4. If this is the first deployment and the database has no administrator, set the optional `BootstrapAdmin__Password` secret (minimum 12 characters with upper/lowercase, number, and symbol). There is no source-code default administrator password; leave this variable unset after the first administrator exists.
5. Set `IOT_FIRMWARE_STORAGE_PATH=/app/firmware` and `IOT_FIRMWARE_MAX_BYTES=52428800` (or equivalent Dokploy environment values).
6. Mount persistent storage at `/app/firmware`; firmware metadata is stored in PostgreSQL but the binary is stored in this mounted directory.
7. Add a domain pointing to container port `8080`. Set **Path** to `/`, keep **Internal Path** at its default `/` (or empty), and disable **Strip Path** so both `/api/...` and `/hubs/...` reach the Backend unchanged. For `myhelpdesk-be.wanmixc.dev`, enable HTTPS. A domain restricted to `/api` serves REST but excludes SignalR.

Frontend configuration:

1. Select the GitHub provider, repository `MyHelpDesk`, branch `main`, build path `/`, and Dockerfile build type.
2. Set these build arguments to the public Backend URL:
   - `VITE_API_URL=http://api.example.com/api`
   - `VITE_IOT_API_URL=http://api.example.com/api`
3. Set `VITE_WAD_DEVICE_MANAGEMENT_MODE=api` so WAD device management loads the PostgreSQL-backed control plane.
4. Set the runtime environment variable `BACKEND_UPSTREAM=api.example.com`.
5. Add a domain pointing to container port `80`.

Deploy the Backend first, then the Frontend. Verify the Frontend login page, a normal authenticated API request, Live Chat, and the online-user list. Keep both domains on the same scheme in production; use HTTPS for both when TLS is configured.

Dokploy's GitHub provider can deploy each private repository directly, but a parent Compose deployment that clones a private submodule may not receive the same GitHub App credentials for the nested clone. That is why the production setup uses two Applications. See the [Dokploy GitHub provider documentation](https://docs.dokploy.com/docs/core/github) and [provider documentation](https://docs.dokploy.com/docs/core/providers).

## Repository layout

The deployment repository contains the frontend as a Git submodule:

```text
APIHelpDesk/
  MyHelpDesk/          # Git submodule -> fikriridho177-ai/MyHelpDesk
  deployment/
    docker-compose.yml
```

The default `MYHELPDESK_CONTEXT=../MyHelpDesk` is relative to `deployment/docker-compose.yml`. It therefore reads the Frontend submodule separately from the Backend source. If a different local FE checkout is required, change `MYHELPDESK_CONTEXT` in `deployment/.env` to an absolute path or another path relative to the Compose file.

## First deployment

Clone the Backend repository and initialize the separate Frontend repository:

```powershell
git clone --recurse-submodules https://github.com/fikriridho177-ai/APIHelpDesk.git
Set-Location APIHelpDesk
git submodule status
```

For a local integrated stack, use the Compose file below. Do not use this Compose application as the production Dokploy deployment unless the Dokploy Git provider is known to authenticate the private Frontend submodule.

Create the host-only environment file and fill in the real values for databases, JWT, ECS, and optional WebGIS settings:

```powershell
Copy-Item deployment/.env.example deployment/.env
notepad deployment/.env
```

Validate the Compose model before starting containers. Review the output locally and do not paste connection strings or JWT values into tickets or chat:

```powershell
docker compose --env-file deployment/.env -f deployment/docker-compose.yml config
```

Build and start the stack:

```powershell
docker compose --env-file deployment/.env -f deployment/docker-compose.yml up -d --build --remove-orphans
docker compose --env-file deployment/.env -f deployment/docker-compose.yml ps
```

The frontend is available at `http://localhost:8080/` by default. Set `WEB_PORT` in `deployment/.env` when the host uses another port.

## Update

For the local integrated stack, run the update from the `APIHelpDesk` checkout:

```powershell
git pull --ff-only
docker compose --env-file deployment/.env -f deployment/docker-compose.yml up -d --build --remove-orphans
docker compose --env-file deployment/.env -f deployment/docker-compose.yml ps
```

If the pull reports local changes or cannot fast-forward, stop and review the checkout before rebuilding. Do not discard local changes as part of an ordinary deployment update.

To update the Frontend from its separate upstream repository, run this from the `APIHelpDesk` root after reviewing the incoming changes:

```powershell
git submodule sync -- MyHelpDesk
git submodule update --remote --merge MyHelpDesk
git add .gitmodules MyHelpDesk
git commit -m "chore: update frontend submodule"
git push origin main
```

The Frontend repository remains independently editable and pushable from its own checkout. Dokploy deploys the exact Frontend commit recorded by the Backend repository, so update the submodule pointer in `APIHelpDesk` before deploying a new FE commit through this Compose stack.

For split Dokploy Applications, push changes independently:

- Push `APIHelpDesk` `main` to deploy the Backend Application.
- Push `MyHelpDesk` `main` to deploy the Frontend Application.
- Update the `MyHelpDesk` submodule pointer only when the local integrated Compose stack also needs the new Frontend commit.

## Status and logs

```powershell
docker compose --env-file deployment/.env -f deployment/docker-compose.yml ps
docker compose --env-file deployment/.env -f deployment/docker-compose.yml logs --tail=100 api
docker compose --env-file deployment/.env -f deployment/docker-compose.yml logs --tail=100 web
docker compose --env-file deployment/.env -f deployment/docker-compose.yml logs -f api web
```

The API is intentionally not published on a host port. To inspect its runtime URL without exposing secrets:

```powershell
docker compose --env-file deployment/.env -f deployment/docker-compose.yml exec api printenv ASPNETCORE_URLS
```

After signing in through the frontend, exercise one normal API-backed page, open Live Chat, and open the online-user list. Those paths verify REST, `/hubs/chat`, and `/hubs/presence` through the same origin.

## Rollback

Record the known-good Backend and Frontend commits before updating:

```powershell
git rev-parse HEAD
```

For a rollback, make sure the worktree is clean, fetch the repository, and check out the known-good commit:

```powershell
git fetch origin
git switch --detach <known-good-api-commit>
docker compose --env-file deployment/.env -f deployment/docker-compose.yml up -d --build --remove-orphans
```

For split Dokploy Applications, roll back the Backend and Frontend to compatible commits independently, then redeploy both Applications. There is no automatic database rollback. Check whether the selected application commits are compatible with the current database schema before switching production traffic.

## Configuration and security

- Keep `deployment/.env` on the deployment host; it is ignored by Git.
- Keep `VITE_API_URL=/api` and `VITE_IOT_API_URL=/api` for the integrated stack so browser requests remain same-origin.
- Keep `VITE_WAD_DEVICE_MANAGEMENT_MODE=api` in production; use `demo` only for an intentional local fixture environment.
- For split Dokploy Applications, set both `VITE_*` values to the public Backend URL and set Frontend runtime `BACKEND_UPSTREAM` to the Backend hostname without a scheme or path.
- Keep the API firmware directory on persistent storage. Recreating the API container without `/app/firmware` loses uploaded `.bin` packages even though their PostgreSQL metadata remains.
- Set `Cors__Origins__0` to the exact frontend origin used by the browser, including the scheme and port when present (for example `http://helpdesk.example.com`). This is required for SignalR WebSocket negotiation.
- For legacy SQL Server instances that fail during the pre-login TLS handshake, add `Encrypt=False;TrustServerCertificate=True` to each SQL Server connection string. Keep PostgreSQL connection strings in PostgreSQL format; do not add SQL Server `Encrypt` keywords to them.
- Do not put passwords, connection strings, JWT keys, or access tokens in Dockerfiles, Compose files, or committed frontend files.
- Set `BootstrapAdmin__Password` only as a Dokploy/runtime secret when a first administrator must be created; never commit its value or paste it into logs.
- Use a JWT key of at least 32 random characters and rotate it through Dokploy secrets when exposure is suspected.
- Verify the deployment file is ignored with `git check-ignore -v deployment/.env`.
- Rotate any credential that has been exposed outside the protected deployment host, even if the value is later moved into `.env`.
- Only publish the frontend port. Do not add database ports to this Compose stack.

## WAD field reports and private photos

Before deploying this API version, back up PostgreSQL and manually run `sql/2026-11-16-wad-reporting.sql` on the intended database. It is additive/idempotent and creates `WadObject`, `WadReport`, and `WadReportPhoto`, including report/object/photo foreign keys and retry request-ID indexes. It does not grant permissions or seed operational master data. Do not run `sql/wad-reporting-demo-fixture.sql` on production; it is an explicit, labeled test fixture.

**Pre-rename script (label added 2026-11-26).** `sql/2026-11-16-wad-reporting.sql` and `sql/wad-reporting-demo-fixture.sql` use the pre-rename table names (`WadObject`, `WadReport`, `WadReportPhoto`). Run them only on a database that has **not yet** run `sql/2026-11-26-rename-tables-mst-utl-trn.sql`. After the rename, the DDL script would create empty duplicate legacy tables, and the fixture would insert into a non-existent legacy table. The current code uses `MstWadObject`, `TrnWadReport`, and `TrnWadReportPhoto`. For a fresh install, run this script first, then the rename migration (see "Historical SQL scripts and rename compatibility" below).

Populate `WadObject` from verified business masters: module, unique code, name, type, region, location, and the relevant parcel area or project target/unit/PIC/dates. Peat references are in centimetres; `ELEVATION` means reference minus measured elevation, `EXPOSED_ROD` means measured exposed length minus reference. Leave method/reference/thresholds null until confirmed by WAD. `VerifyDropCm` and `CriticalDropCm` are master-specific, not assumed constants. A report keeps its reference/method snapshot on same-object edits. `IsDemo=true` must be used for any test object; do not mix demo and operational regions.

All four pages use the existing `WAD_ECS_STASIUN` menu permission: Read for list/detail/photos, Create for new reports/photo attachments, Update for editing/removing photos. Edits and attachments additionally require ownership or superadmin. Grant these deliberately in menu access; no new blanket admin grants are applied by the migration. Creator and UTC audit timestamps are server-generated; the UI displays audit time in WIB.

In **MyHelpDesk Backend > Environment**, set `Wad__Uploads__Path=/app/App_Data/wad-photos`. In **Mounts**, attach a persistent named volume (for example `wad_photos`) to that exact container path. Ensure the ASP.NET runtime UID can write there. The image prepares the default directory for its non-root runtime user. Do not mount photos in `wwwroot`, the frontend, or a public static directory: the API rejects a root under its web root and requires Bearer authentication for every photo GET. For local integrated Compose, add `wad_photos:/app/App_Data/wad-photos` under API volumes and declare `wad_photos` in the top-level volumes block before starting the stack.

Keep the API and frontend on HTTPS, preserve `/api/wad/...` proxy paths, and allow a 6 MB multipart request at every reverse proxy. The frontend Nginx API location has this limit; each photo is still limited to 5 MB by the API. A report allows five JPEG/PNG/WebP images and no-photo reports. SkiaSharp validates the actual image with a 40-megapixel decoded-size limit; Linux native assets are included. A physical mobile camera test is still required on the target device/browser.

Back up the photo volume together with PostgreSQL. Do not remove that volume during redeploy/rollback. Report and photo requests use stable UUIDs for retry; upload metadata is transactional and concurrent attachments are serialized per report. Failed writes remove their files; an unconfirmed transaction leaves the file for database-aware cleanup instead of risking a broken reference. The cleanup worker checks daily and only removes server-named, unreferenced image files older than 24 hours. Keep the upload root dedicated to WAD; orphan cleanup is not a substitute for backups.

Deployment order: SQL and verified masters → persistent Backend volume/environment → Backend → Frontend. Split Dokploy applications deploy their own repositories; update the FE submodule pointer only for the integrated stack. Verify authenticated create/edit/detail, two-photo upload, refresh, unauthorized photo rejection, and photo survival after a controlled container recreation. Never commit local migration runners, browser harnesses, sessions, or credentials.

Local verification on 2026-11-16 used authenticated UI requests to the development-configured PostgreSQL database (not a localhost database): seven labeled demo reports and five labeled test images remained readable after API restart and browser reload. Checks covered all four modules, optional photos, corrupt-image rejection and retry, parallel duplicate report/photo requests, the five-photo concurrency limit, backdated project reports and edits, latest flood status, filters, API pagination, private-media rejection, and desktop/mobile-width layouts. The 68 WAD backend tests and four WAD frontend tests passed, as did the frontend production build. The full frontend suite still had five existing sensor/monitoring presentation assertion failures outside these changes. Runtime photo files are excluded from Git and Docker build context.

The local verification does not verify live mounts. On 2026-11-16, a request from the development machine to `https://asd.rsuppkb.co.id` timed out, and the new `/api/wad/objects` endpoint on the known Dokploy Backend returned 404 before deployment. The target hostname routing, actual persistent mount, physical mobile camera, and redeploy survival must therefore be checked on the deployment host/device before claiming production readiness.

## Real-time MQTT bridge and OTA

Before deploying this API version, back up PostgreSQL and manually run `sql/2026-11-17-iot-mqtt-bridge.sql`. It is additive/idempotent: it adds `IotOtaJob.JobNumber` (identity, unique index) and `IotDeviceAgent.LastBatteryVolt`. It does not change permissions or device records.

**Pre-rename script (label added 2026-11-26).** This script uses the pre-rename names `"IotOtaJob"` and `"IotDeviceAgent"`. Run it only before `sql/2026-11-26-rename-tables-mst-utl-trn.sql`. After the rename those relations no longer exist, so the `ALTER TABLE` statements fail with "relation does not exist". The current equivalents are `TrnIotOtaJob.JobNumber` and `MstIotDeviceAgent.LastBatteryVolt`, which the production database already has.

Broker requirements: MQTT over TCP `1883` for ESP devices and MQTT over WebSocket `9001` for the browser (EMQX 5 uses `8083`/`8084`). A ready-to-edit Eclipse Mosquitto config lives in `deployment/mosquitto/mosquitto.conf`, with `deployment/mosquitto/acl` granting firmware read/write on `rsup/wad/devices/#` and a browser account read-only on status/telemetry plus publish on `cmd`. It enables persistence and retain, and it keeps anonymous access disabled:

```powershell
docker run --rm -v "${PWD}/deployment/mosquitto:/work" eclipse-mosquitto:2 sh -c `
  "mosquitto_passwd -c -b /work/passwd DataLogger 'GANTI-PASSWORD' && mosquitto_passwd -b /work/passwd WebViewer 'GANTI-PASSWORD-WEB'"
docker run --name helpdesk-mosquitto --restart unless-stopped `
  -p 1883:1883 -p 9001:9001 `
  -v ${PWD}/deployment/mosquitto/mosquitto.conf:/mosquitto/config/mosquitto.conf:ro `
  -v ${PWD}/deployment/mosquitto/acl:/mosquitto/config/acl:ro `
  -v ${PWD}/deployment/mosquitto/passwd:/mosquitto/config/passwd:ro `
  -v helpdesk_mosquitto:/mosquitto/data `
  eclipse-mosquitto:2
```

The browser build embeds `VITE_MQTT_USERNAME`/`VITE_MQTT_PASSWORD`, so they are visible to any signed-in user. Use a dedicated browser account that can only subscribe status/telemetry/cmd-ack/ota-status and publish `rsup/wad/devices/+/cmd`; it must not publish telemetry or OTA commands. Keep the firmware `DataLogger` credentials only on the device and in the Backend. Because the browser can publish `cmd`, restrict the Manajemen Perangkat page with its menu permission and rotate the browser account if the bundle is exposed.

Set on the **Backend**: `MQTT_BROKER_URL=mqtt://<broker-host>:1883`, `MQTT_USERNAME`, `MQTT_PASSWORD`, `MQTT_TOPIC_PREFIX=rsup/wad`, and `IOT_OTA_PUBLIC_BASE_URL=https://<public-api-origin>`. Leave `MQTT_BROKER_URL` empty to disable the bridge: the API still starts and OTA assignment returns a stored job with a warning instead of a published command. To persist telemetry through the EMQX webhook instead of the bridge, set `IOT_WEBHOOK_SECRET` and leave `MQTT_BROKER_URL` empty; the endpoint is `POST /api/iot/webhook/emqx` and returns `202 skipped` while the bridge is connected. See `docs/IOT_REALTIME_WEBHOOK.md` for the rule SQL and HTTP action body.

Set on the **Frontend** build (Dokploy build args or the `web` build args in `docker-compose.yml`): `VITE_MQTT_WS_URL=wss://<public-origin>/mqtt`, `VITE_MQTT_TOPIC_PREFIX=rsup/wad`, plus `VITE_MQTT_USERNAME`/`VITE_MQTT_PASSWORD` for the browser account. The frontend subscribes to `…/devices/+/status`, `…/devices/+/telemetry`, `…/devices/+/cmd/ack`, and `…/devices/+/ota/status`, and publishes `…/devices/+/cmd` from the live telemetry panel. If the socket is unavailable it falls back to REST polling, so leaving `VITE_MQTT_WS_URL` empty is a valid polling-only deployment (the command buttons stay disabled).

To serve the WebSocket same-origin, uncomment the `/mqtt` block in `nginx.conf`, define `MQTT_UPSTREAM` (the file is rendered as a template), and terminate TLS at the proxy. Devices download firmware from `GET /api/iot/ota/download/{job_number}` using `X-Device-ID` and `X-Device-Key`; the URL published in the OTA command uses `IOT_OTA_PUBLIC_BASE_URL` so a proxied `http` request scheme cannot leak into the device command. Devices must store `device_id` and `device_key` in NVS/EEPROM because OTA reboots must preserve them.

Verification after deployment: publish a retained `online` status for a provisioned device, confirm `IotDeviceAgent` status/last seen/firmware/IP/RSSI/battery and a telemetry report row appear, stop the publisher and confirm the LWT marks the device offline, then submit an OTA assignment and watch `DOWNLOADING → FLASHING → REBOOTING → SUCCESS` arrive on `ota/status`. Firmware downloads require the device key; a request with only `X-Device-ID` must return `401`.

## Troubleshooting

### Frontend build cannot find `MyHelpDesk` in the local stack

Check that the `MyHelpDesk` submodule is initialized in the APIHelpDesk checkout:

```powershell
git submodule update --init --recursive
```

The default context is `../MyHelpDesk` relative to `deployment/docker-compose.yml`. If a custom checkout is intended, verify `MYHELPDESK_CONTEXT` in `deployment/.env`. The split Dokploy Frontend Application uses the `MyHelpDesk` repository directly and does not use this submodule path.

### Frontend loads but API calls fail

Confirm that the integrated build uses `/api`, or that the split build has the public Backend URL embedded in `VITE_API_URL` and `VITE_IOT_API_URL`. A direct browser URL such as `http://localhost:5000/api` is a development configuration and is not used by the production split stack.

If the split Frontend returns `502 Bad Gateway`, inspect the Nginx logs first. An error such as `host not found in upstream "api"` means `BACKEND_UPSTREAM` was not set on the Frontend Application; set it to the public Backend hostname and redeploy.

### Live Chat or online users do not update

First check whether the hub requests reach the Backend. A browser error about a missing `Access-Control-Allow-Origin` header can also mean Traefik returned a 404 before the request reached ASP.NET Core. Adding origins to the API CORS policy cannot change that proxy response.

Compare REST and both SignalR preflight requests (replace the URLs for another deployment):

```powershell
$backend = 'https://myhelpdesk-be.wanmixc.dev'
$frontend = 'https://myhelpdesk.wanmixc.dev'
$paths = @('/api/auth/login', '/hubs/chat/negotiate?negotiateVersion=1', '/hubs/presence/negotiate?negotiateVersion=1')
foreach ($path in $paths) {
    Write-Output $path
    curl.exe --silent --show-error --max-time 15 --include --request OPTIONS "$backend$path" --header "Origin: $frontend" --header 'Access-Control-Request-Method: POST' --header 'Access-Control-Request-Headers: authorization,x-signalr-user-agent'
}
```

All three should return `204` with `Access-Control-Allow-Origin: https://myhelpdesk.wanmixc.dev`. If REST succeeds but the hubs return a plain `404 page not found` without `Server: Kestrel`, check **MyHelpDesk Backend > Domains** in Dokploy:

| Setting | Value |
| --- | --- |
| Host | `myhelpdesk-be.wanmixc.dev` |
| Path | `/` |
| Internal Path | `/` (default), or empty |
| Strip Path | Disabled |
| Container Port | `8080` |
| HTTPS | Enabled |

Save the domain and repeat the checks. Dokploy Application domain changes apply immediately; Docker Compose domain changes require redeployment. If the deployment intentionally restricts paths, keep the `/api` route and add a `/hubs` route to the same Backend service without stripping or adding a prefix. See the [Dokploy Domains documentation](https://docs.dokploy.com/docs/core/domains).

Then verify that both hub endpoints are mapped. Without an access token, these requests should return `401` with the frontend CORS header, rather than `404`:

```powershell
foreach ($hub in @('chat', 'presence')) {
    curl.exe --silent --show-error --max-time 15 --include --request POST "$backend/hubs/$hub/negotiate?negotiateVersion=1" --header "Origin: $frontend"
}
```

A successful preflight alone does not prove a hub exists: the API's global CORS middleware can answer OPTIONS for an unmapped path. Keep the frontend hub URLs at `/hubs/chat` and `/hubs/presence`; `/api/hubs/...` is not mapped by the Backend. After both checks pass, sign in and verify Live Chat and the online-user list in the browser.

If the requests reach Kestrel but the expected CORS header is still missing, inspect the `api` log for the browser origin. Add that exact origin under `Cors__Origins__0`, then redeploy the Backend. The CORS policy allows credentials for configured exact origins; the Nginx configuration must keep HTTP/1.1 and forward Upgrade/Connection headers. Rebuild the web image after changing `nginx.conf`.

### API starts but cannot load data

Check the connection string names and network routes in `deployment/.env`, then inspect `docker compose logs api`. The stack does not create or migrate the external databases.

### SQL Server pre-login TLS handshake fails

If the API log contains `Encryption(ssl/tls) handshake failed` or `Received an unexpected EOF`, confirm that the SQL Server connection string has `Encrypt=False;TrustServerCertificate=True`. If the error persists after a fresh deployment, the SQL Server may enforce encryption with an incompatible TLS configuration; fix the SQL Server certificate/TLS policy or use a private VPN route to a compatible instance. Do not publish SQL Server port `1433` to the public internet.

## Table rename release 2026-11-26 (Mst/Utl/Trn standardization)

This release renames 25 PostgreSQL tables in `helpdeskasd` (`public` schema) to the `Mst`/`Utl`/`Trn` PascalCase convention, e.g. `WadObject` → `MstWadObject`, `trx_wad_log_overflow` → `TrnWadOverflowLog`, `IotDeviceReport` → `TrnIotDeviceReport`, `MstQcNumberSeq` → `UtlQcNumberSeq`. Entity class names, API payloads, and endpoints do not change; only the physical table names change. The seven `IotCleanupBackup_20261124_*` tables are never touched.

**This migration and the code changes must be deployed together in one maintenance window.** The new code expects the new table names and the old code expects the old names; running either side alone breaks IoT/MQTT ingest, WAD pages, QC numbering, or request logging.

Files:

- `sql/2026-11-26-rename-tables-mst-utl-trn.sql` — forward migration (idempotent, advisory-locked, renames tables and best-effort renames sequences/indexes/constraints).
- `sql/2026-11-26-rename-tables-mst-utl-trn-rollback.sql` — full rollback.

Deploy order:

1. Back up PostgreSQL (`pg_dump`), including row counts for the 25 tables.
2. Run the forward migration against the production database and confirm the output lists 25 renamed tables with no error.
3. Verify row counts per table match the pre-migration counts.
4. Deploy Backend and Frontend. Verify: request log view, QC numbering (create one draft inspection), WAD pages (overflow logs, subsiden, photos), live telemetry/OTA status, and MQTT bridge ingest.
5. Check the two views (`VwLynRequestMonitoring`, `VwQcApprovalPending`) still query successfully — PostgreSQL views follow the rename by OID.

Rollback: run `sql/2026-11-26-rename-tables-mst-utl-trn-rollback.sql`, then redeploy the previous Backend/Frontend commits. The rollback restores table names and the original sequence/index/constraint names.

Status: verified on a local throwaway PostgreSQL 18 cluster loaded with a production schema + data copy — all 25 tables renamed, row counts identical before and after, views queryable, and rollback fully restores the original names. It has **not** been run on the production database; run and verify it on the target environment as above before opening the service to users.

### Historical SQL scripts and rename compatibility

Every `sql/*.sql` file below was reviewed against the rename on 2026-11-26. Scripts marked **pre-rename only** must not be run against a database that has already applied the forward rename migration. None of these scripts were executed on production during this review.

**Meaning of the `[RENAME 2026-11-26]` label.** The label is an audit marker added to the file header on 2026-11-26; it does **not** mean the script has already been applied, and it does not make the script safe to rerun. It only flags that the file was reviewed against the Mst/Utl/Trn rename and states what happens before vs. after it. The authoritative decisions are the "Before rename" / "After rename" columns below and the schema-condition matrix after them.

| Script | Objects / purpose | Before rename | After rename |
| --- | --- | --- | --- |
| `2026-11-07-iot-ota-control-plane.sql` | Creates the IoT control-plane tables (`IotDeviceAgent`, `IotDeviceCredential`, `IotOtaJob`, …) | Valid | **Pre-rename only.** `CREATE TABLE IF NOT EXISTS` recreates empty legacy tables next to the renamed ones |
| `2026-11-11-qc-core-schema.sql` | Creates QC tables including `HistoryQcInspection` | Valid | **Pre-rename only.** Creates a duplicate legacy `HistoryQcInspection` |
| `2026-11-16-wad-reporting.sql` | Creates `WadObject`, `WadReport`, `WadReportPhoto` | Valid | **Pre-rename only.** Creates empty legacy duplicates |
| `2026-11-17-wad-real-data.sql` | Creates and seeds `mst_wad_bangunan_air`, `trx_wad_log_overflow*`, `trx_wad_subsiden*`, `trx_wad_sipon`, `trx_wad_lahan_tergenang` | Valid | **Pre-rename only.** Recreates the legacy snake_case tables; constraints/FKs would no longer match the renamed data |
| `2026-11-17-iot-mqtt-bridge.sql` | `ALTER` on `IotOtaJob`, `IotDeviceAgent` | Valid | **Pre-rename only.** Fails: relation does not exist |
| `2026-11-18_monitoring_views.sql` | Recreates monitoring views (`VwLynRequestMonitoring` uses `HistoryLynRequestLog`) | Valid | **Pre-rename only.** Fails: `HistoryLynRequestLog` does not exist |
| `2026-11-19-iot-test-device-cleanup.sql` | Dry-run/DELETE cleanup of test IoT rows | Valid | **Pre-rename only.** Fails: legacy IoT relations do not exist |
| `2026-11-19-qc-foundation.sql` | Creates QC foundation tables incl. `MstQcNumberSeq` | Valid | **Pre-rename only.** Creates an unused duplicate `MstQcNumberSeq` beside `UtlQcNumberSeq` |
| `2026-11-19-qc-foundation-rollback.sql` | Drops QC foundation tables | Valid | **Pre-rename only.** Would not touch the renamed `UtlQcNumberSeq`; do not use as a post-rename rollback |
| `2026-11-19-qc-fase2-workflow.sql` | Adds QC workflow objects/views referencing `HistoryQcInspection` | Valid | **Pre-rename only.** Fails on the missing legacy relation |
| `2026-11-23-rename-device-type-awlcr-esp32.sql` | Data update on `IotDeviceAgent` | Valid | **Pre-rename only.** Fails: relation does not exist |
| `2026-11-26-persil-master-sync.sql` | Creates `MstPersil` (name unchanged) and adds `Latitude`/`Longitude` to `WadObject` | Valid — **must run before the rename** | **Partially incompatible.** `CREATE TABLE IF NOT EXISTS "MstPersil"` is harmless, but `ALTER TABLE "WadObject"` fails and the wrapping transaction rolls back |
| `2026-11-26-gis-edit-staging.sql` | Creates `TrnGisLayerEdit` with FK to `TrnLynRequest` | Valid | **Compatible both.** Names are already final |
| `2026-11-26-wad-persil-identity.sql` | Adds nullable `persil_master_id` + FK/index to `TrnWadSipon`, `TrnWadLahanTergenang` | N/A — guard rejects pre-rename schema | **Post-rename only.** Run after the rename and `MstPersil` exist; no backfill |
| `2026-11-26-wad-persil-identity-rollback.sql` | Archives non-null `persil_master_id` links into `UtlWadPersilLinkArchive`, then drops the link columns/FK/indexes (text `persil` kept) | N/A | **Post-rename only.** Row data is preserved; archived links can be restored with the documented UPDATE after re-applying the forward migration |
| `wad-reporting-demo-fixture.sql` | Demo/test rows for WAD reports | Dev/test only | Dev/test only; would target the legacy table |
| `contoh_sensus_rna_ulat_api.sql` | Example query using `HistorySnsLog` | Example only | Example only; must be updated to `TrnSnsLog` before reuse |
| `2026-11-18_rename_tables_category_prefix.sql` and `2026-11-18_rename_tables_rollback.sql` | The previous (Nov 18) rename and its rollback | Historical | **Do not run.** Already applied; rerunning would target names that no longer exist |

Fresh-install order (new database, no HelpDesk tables yet):

1. Run the historical DDL/seeds in chronological order (`2026-10-19` … `2026-11-26-persil-master-sync.sql`), skipping `*.rollback.sql`, `wad-reporting-demo-fixture.sql` (unless a demo environment), and `contoh_*.sql`.
2. Run `sql/2026-11-26-rename-tables-mst-utl-trn.sql` (forward rename).
3. Run `sql/2026-11-26-gis-edit-staging.sql`.
4. Run `sql/2026-11-26-wad-persil-identity.sql` (optional link columns; nullable, no backfill).
5. Deploy the Backend/Frontend commit that expects the new names.

Upgrade of the existing production database (already has all historical tables and scripts applied):

1. Do not rerun any historical script.
2. Follow the deploy order above (backup → forward rename → verify counts → `2026-11-26-wad-persil-identity.sql` → deploy code → verify).
3. Rollback is the provided rollback migration plus the previous code commits; historical rollback scripts are not a substitute. The persil-identity rollback archives non-null `persil_master_id` links into `UtlWadPersilLinkArchive` before dropping the columns, so every transaction row, its `persil` text, and its master link remain recoverable.

Which scripts are actually needed, by schema condition (checked read-only on 2026-11-26):

| Current schema condition | Required scripts | Do not run |
| --- | --- | --- |
| Empty database (fresh install) | Historical DDL/seeds chronologically → `persil-master-sync` → `rename-tables` → `gis-edit-staging` → `wad-persil-identity` | Any `*.rollback.sql`; demo/example scripts in production |
| Production today: 25 old names; `MstPersil` and `TrnGisLayerEdit` already exist | `rename-tables` (verify row counts) → `wad-persil-identity`; skip re-creating `MstPersil`/`TrnGisLayerEdit` (idempotent scripts, but confirm they are the same objects) | Every historical script (would create duplicate legacy tables); `persil-master-sync` before rename (its `ALTER TABLE "WadObject"` fails and rolls back) |
| Post-rename, before identity link | `wad-persil-identity` only | `persil-master-sync` (legacy `WadObject` no longer exists); rename forward/rollback again |
| Post-identity link | No migration; deploy the matching code | `wad-persil-identity` is idempotent but unnecessary; rollback only with the archive plan below |

Persil-link rollback order (only if the identity link must be removed):

1. Run `sql/2026-11-26-wad-persil-identity-rollback.sql`. It copies every non-null link to `UtlWadPersilLinkArchive` inside the same transaction before dropping the columns.
2. Deploy the previous code commit (reads `persil` text only).
3. If the link is reintroduced later, run `sql/2026-11-26-wad-persil-identity.sql` and restore from the archive:
   `UPDATE "TrnWadSipon" t SET persil_master_id = a."PersilMasterId" FROM "UtlWadPersilLinkArchive" a WHERE a."SourceTable"='TrnWadSipon' AND a."SourceId"=t.id AND t.persil_master_id IS NULL;`
   (repeat for `TrnWadLahanTergenang`). Verify the count equals the archive count for each table.
4. Do not drop `UtlWadPersilLinkArchive` until the restored counts are verified and the owner approves.


# IoT Realtime WebSocket dan Webhook EMQX

Dokumen ini menjelaskan dua jalur data untuk perangkat `AWLCR_ESP32`:

1. **WebSocket browser ↔ EMQX** — angka sensor tampil seketika dan tombol perintah dikirim langsung ke perangkat.
2. **Webhook EMQX → Backend .NET → PostgreSQL** — payload yang sama disimpan di latar belakang untuk riwayat grafik.

Topik MQTT:

| Topik | Arah | Isi |
| --- | --- | --- |
| `rsup/wad/devices/{device_id}/status` | perangkat → broker | status `online`/`offline`, firmware, IP, RSSI (retained + LWT) |
| `rsup/wad/devices/{device_id}/telemetry` | perangkat → broker | suhu, kelembaban, jarak, tinggi air, curah hujan, `source_mode` |
| `rsup/wad/devices/{device_id}/cmd` | browser/backend → perangkat | `reboot`, `sync_rtc`, `set_interval`, `set_ref_height`, `clear_buffer` |
| `rsup/wad/devices/{device_id}/cmd/ack` | perangkat → broker | hasil eksekusi perintah |

## 1. WebSocket browser

Frontend memakai `mqtt` (MQTT.js) di `src/features/ecs/deviceManagement/liveMqtt.ts`:

- URL: `VITE_MQTT_WS_URL` (contoh produksi `wss://<public-origin>/mqtt`).
- Subscribe: `status`, `telemetry`, `cmd/ack`, `ota/status`.
- Publish: `cmd` saat tombol **Reboot perangkat** atau **Terapkan interval** dipakai di tab Diagnostik halaman Manajemen Perangkat.
- Bila socket putus, halaman tetap memakai polling REST dan menampilkan snapshot telemetry terakhir dari database.

EMQX 5 menyediakan listener WebSocket (`8083`) dan WebSocket TLS (`8084`). Terminasi TLS boleh dilakukan di Nginx:

```nginx
location /mqtt {
    proxy_pass http://<emqx-host>:8083/mqtt;
    proxy_http_version 1.1;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_set_header Host $host;
}
```

**Izin broker.** Akun browser harus bisa:

- subscribe `rsup/wad/devices/+/status`,
- subscribe `rsup/wad/devices/+/telemetry`,
- subscribe `rsup/wad/devices/+/cmd/ack`,
- subscribe `rsup/wad/devices/+/ota/status`,
- publish `rsup/wad/devices/+/cmd`.

Kredensial browser tertanam di bundle, sehingga siapa pun yang bisa membuka halaman dapat mengirim perintah ke perangkat. Batasi akses halaman Manajemen Perangkat lewat permission menu, dan jangan pakai akun broker yang juga boleh mengubah topik lain. EMQX saat ini berjalan tanpa autentikasi; selama kondisi itu dipertahankan, tombol perintah aktif untuk semua pengguna halaman.

## 2. Webhook EMQX ke backend

Endpoint:

```text
POST /api/iot/webhook/emqx
Header: X-Webhook-Token: <IOT_WEBHOOK_SECRET>
```

Secret dibaca dari `IOT_WEBHOOK_SECRET` atau `IoT:Webhook:Secret`. Bila secret kosong, endpoint mengembalikan `503` dan tidak menerima data. Perbandingan token memakai SHA-256 + `FixedTimeEquals`.

Body yang diterima:

```json
{
  "topic": "rsup/wad/devices/AWLCR-002/telemetry",
  "payload": "{\"device_id\":\"AWLCR-002\",\"temperature\":29.4}",
  "qos": 1,
  "timestamp": 1763900000000
}
```

`payload` boleh berupa string JSON, objek JSON, atau string base64 dengan `"payload_encoding":"base64"`. Hanya topik berakhiran `/telemetry` atau `/status` di bawah prefix `rsup/wad/devices/` yang diproses.

### Aturan EMQX

Buat dua rule (Rule Engine → Rules) dengan SQL:

```sql
SELECT topic, payload, qos, timestamp
FROM "rsup/wad/devices/+/telemetry"
```

```sql
SELECT topic, payload, qos, timestamp
FROM "rsup/wad/devices/+/status"
```

Tambahkan action **HTTP Server**:

- Method: `POST`
- URL: `https://<public-api-origin>/api/iot/webhook/emqx`
- Header: `Content-Type: application/json`
- Header: `X-Webhook-Token: <IOT_WEBHOOK_SECRET>`
- Body:

```json
{"topic":"${topic}","payload":${payload},"qos":${qos},"timestamp":${timestamp}}
```

Bila EMQX mengirim `payload` sebagai string (bukan JSON mentah), gunakan `"payload":"${payload}"`; endpoint akan mem-parse string tersebut.

### Satu penulis database

Bridge MQTT backend dan webhook memakai jalur ingest yang sama. Agar tidak ada baris ganda:

- Jika `MQTT_BROKER_URL` diisi dan bridge terhubung, endpoint webhook menjawab `202 {"status":"skipped","reason":"mqtt-bridge-active"}` karena bridge sudah menyimpan payload.
- Untuk menjadikan webhook sebagai penulis utama, kosongkan `MQTT_BROKER_URL` pada backend, lalu aktifkan rule webhook di EMQX.
- Jangan mengaktifkan keduanya sekaligus tanpa menerima risiko duplikasi.

Data tersimpan di `TrnIotDeviceReport` (`Kind = mqtt-telemetry`) dengan `PayloadJson` bertipe `jsonb`, sehingga grafik harian/bulanan dapat membaca `temperature`, `humidity`, `water_level_cm`, dan `rainfall_mm`.

### Verifikasi manual

```bash
curl -i -X POST https://<public-api-origin>/api/iot/webhook/emqx \
  -H "Content-Type: application/json" \
  -H "X-Webhook-Token: $IOT_WEBHOOK_SECRET" \
  -d '{"topic":"rsup/wad/devices/AWLCR-002/telemetry","payload":"{\"device_id\":\"AWLCR-002\",\"temperature\":29.4,\"humidity\":61,\"water_level_cm\":85.2,\"rainfall_mm\":0.28}"}'
```

Respons yang diharapkan: `202` dengan `status: accepted` (bridge nonaktif) atau `skipped` (bridge aktif). Periksa baris baru di `TrnIotDeviceReport` dan status perangkat menjadi `Online`.

## 3. Profil perangkat `AWLCR_ESP32`

Firmware mengirim `deviceType = AWLCR_ESP32`. Profil lama yang masih `DATALOGGER` akan ditolak heartbeat dengan `400` (`fields: ["deviceType"]`). Jalankan `sql/2026-11-23-rename-device-type-awlcr-esp32.sql` setelah dry-run dan persetujuan operator. Script menyimpan cadangan di `IotDeviceTypeBackup_20261123` dan menyediakan blok rollback.

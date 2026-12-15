# Migrate eRemote Server OSS → Pro

This guide moves the existing OSS hbbs/hbbr stack (EC2 / `44.193.201.152`) to
**RustDesk Server Pro** while keeping Cortalis **eRemote Server** branding and,
when possible, the same identity key so already-deployed clients keep working.

## What changes

| Item | OSS (before) | Pro (after) |
|------|--------------|-------------|
| Image | ECR `eremote-server` (built from this repo) | `rustdesk/rustdesk-server-pro` |
| Console | None | Web UI on **21114** (or HTTPS via reverse proxy) |
| API | None | Same host as console (`api-server` for clients) |
| Relay flag | `hbbs -r <ip>:21117` | Omit unless relay host/port differs from ID host |
| License | N/A | RustDesk Server Pro license required |

## Prerequisites

1. Valid RustDesk Server Pro license.
2. Backup of the host data directory (typically `/opt/eremote` or `./data`):
   - `id_ed25519` (private — never commit)
   - `id_ed25519.pub`
   - `db_v2.sqlite3` (optional; Pro may recreate peer state)
3. Maintenance window; expect brief disconnects for enrolled endpoints.
4. Security group / firewall opens **21114/tcp** in addition to 21115–21119.

## Cutover steps (same host)

1. **Backup**
   ```bash
   sudo tar -czf ~/eremote-oss-backup-$(date +%Y%m%d).tgz -C /opt eremote
   ```

2. **Stop OSS containers**
   ```bash
   cd /path/to/eremote-server
   docker compose down
   # or: docker stop eremote-hbbs eremote-hbbr && docker rm eremote-hbbs eremote-hbbr
   ```

3. **Pull Pro compose** from branch/PR that converts this repo, ensure `./data`
   (or `/opt/eremote`) still contains `id_ed25519` / `.pub`.

4. **Start Pro** (Linux EC2 — host networking):
   ```bash
   docker compose pull
   docker compose up -d
   ```

5. **Verify keys**
   ```bash
   cat data/id_ed25519.pub   # should match the key already distributed to clients
   ```

6. **Open console** at `http://<server-ip>:21114`  
   Default credentials after fresh Pro install: `admin` / `test1234` — **change immediately**.  
   Apply the Pro license in the console.

7. **Configure HTTPS** (recommended) with nginx/Caddy/ALB proxying to `127.0.0.1:21114`.
   Client `API_SERVER` should be `https://your-eremote-host` (or `http://ip:21114` for lab).

8. **Smoke test**
   - Log into Pro console
   - Connect from a tech eRemote client using ID server + key + api-server
   - Confirm a known endpoint appears / can be connected

## Key continuity

- **Keep `id_ed25519` / `.pub`** from OSS whenever possible so existing clients do not
  need a new key.
- If you generate a **new** keypair, every client must get the new `RS_PUB_KEY`
  (rebuild custom client or re-run Ninja `Configure-eRemote.ps1`).
- Do **not** commit private keys. Keep them only on the host volume.

## Parallel host (lower risk)

1. Stand up Pro on a new instance with a **copy** of `id_ed25519` (same key) or a new key.
2. Point a subset of test clients at the new host (`RENDEZVOUS_SERVER` / `API_SERVER`).
3. After drill pass, DNS-cut or update Ninja org field `eRemoteServer` to the new host.
4. Decommission OSS containers on `44.193.201.152` (or retarget that host after backup).

## Rollback

1. `docker compose down` on Pro.
2. Restore previous `docker-compose.yml` (OSS ECR image) and `docker compose up -d`
   with the same `./data` volume.
3. Clients with the same public key resume OSS signaling (no Pro console).

## After cutover

- Mark OSS image build workflow as legacy (do not deploy OSS to production).
- Point eRemote client CI secrets: `RENDEZVOUS_SERVER`, `RS_PUB_KEY`, `API_SERVER`.
- Run the Ninja-down drill (Pro console only) before retiring ConnectWise Control.

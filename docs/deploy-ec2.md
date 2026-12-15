# eRemote Server Pro — EC2 deployment

Deploy **RustDesk Server Pro** as eRemote Server on AWS EC2 (Cortalis).

## Prerequisites

- Ubuntu 22.04+ EC2 instance
- Docker Engine + Compose plugin
- RustDesk Server Pro license
- Security group:
  - TCP **21114–21119**
  - UDP **21116**
  - TCP 80/443 if using HTTPS reverse proxy
- Optional: Elastic IP / DNS name for the console

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│ EC2                                                          │
│  hbbs (Pro)  — ID + API/console (:21114) + :21115-21116,18 │
│  hbbr (Pro)  — relay :21117, :21119                          │
│  volume: /opt/eremote → container /root                      │
│    id_ed25519, id_ed25519.pub, Pro DB / license files        │
└─────────────────────────────────────────────────────────────┘
```

Use `network_mode: host` (see root `docker-compose.yml`) for Pro licensing.

## Deploy

```bash
sudo mkdir -p /opt/eremote
sudo chown "$USER:$USER" /opt/eremote

git clone https://github.com/Celeratec/eremote-server.git
cd eremote-server

# Reuse existing OSS keys if migrating (see migrate-oss-to-pro.md):
# cp /opt/eremote/id_ed25519* ./data/   OR symlink data -> /opt/eremote
mkdir -p data
# Prefer binding the persistent host dir:
# edit compose volumes to /opt/eremote:/root if desired

docker compose pull
docker compose up -d
```

### Public key

```bash
cat data/id_ed25519.pub
# or: cat /opt/eremote/id_ed25519.pub
```

### Console

1. Browse to `http://<public-ip>:21114`
2. Login `admin` / `test1234` — change password immediately
3. Enter Pro license
4. Create tech users / device groups

### HTTPS (recommended)

Proxy `https://eremote.example.com` → `http://127.0.0.1:21114`.  
Until a Cortalis domain is live, use IP:21114 or an internal placeholder hostname.

Client `API_SERVER` must match the URL techs and endpoints use.

### Security notes

- Never bake `id_ed25519` into images or git
- Restrict 21114 to VPN / admin CIDRs if the console is not behind SSO/HTTPS yet
- Do not deploy the legacy OSS ECR image after cutover

## Migration from OSS on this host

See [migrate-oss-to-pro.md](migrate-oss-to-pro.md).

## Related client config

Set GitHub Actions secrets on the eRemote client repo:

- `RENDEZVOUS_SERVER` — this host
- `RS_PUB_KEY` — `id_ed25519.pub`
- `API_SERVER` — `https://…` or `http://…:21114`

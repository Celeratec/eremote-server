# eRemote Server Pro — MSP setup (Cortalis)

Replace ConnectWise Control–style backup remote support with **eRemote** on
**RustDesk Server Pro**. Company brand: **Cortalis**. Product name: **eRemote**.

Website: placeholder (update when Cortalis domain is live).

## Components

1. **eRemote Server Pro** (this repo’s Compose) — `hbbs` + `hbbr` + web console/API
2. **eRemote client** — https://github.com/Celeratec/eRemote (Cortalis-branded)

## Server

```bash
git clone https://github.com/Celeratec/eremote-server.git
cd eremote-server
mkdir -p data
docker compose up -d
cat data/id_ed25519.pub
```

Open `http://<server>:21114` — change default `admin` / `test1234`, apply license.

### Ports

| Port | Protocol | Service |
|------|----------|---------|
| 21114 | TCP | Web console / API |
| 21115 | TCP | NAT test |
| 21116 | TCP/UDP | ID / heartbeat |
| 21117 | TCP | Relay |
| 21118 | TCP | WebSocket |
| 21119 | TCP | WebSocket relay |

## Client configuration

| Setting | Value |
|---------|--------|
| ID server | `<host>` or `<host>:21116` |
| Key | `id_ed25519.pub` |
| API server | `https://<host>` or `http://<host>:21114` |

NinjaOne remains the mass installer. When Ninja is down, techs use the **Pro
console** (not Ninja launch scripts). See [docs/cutover-drill.md](docs/cutover-drill.md).

## OSS → Pro

See [docs/migrate-oss-to-pro.md](docs/migrate-oss-to-pro.md).

## Legacy

Compiling OSS hbbs/hbbr from this tree is unsupported for production. Use
`rustdesk/rustdesk-server-pro` images only.

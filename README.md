# eRemote Server

**RustDesk Server Pro deployment for [Cortalis](https://example.com) — product name: eRemote**

eRemote Server is Cortalis's self-hosted remote desktop infrastructure. Production
runtime uses official **[RustDesk Server Pro](https://rustdesk.com/pricing)** images
(licensed), not the open-source hbbs/hbbr build formerly published from this repo.

## What you get

| Component | Role |
|-----------|------|
| `hbbs` | ID / rendezvous + Pro API & web console |
| `hbbr` | Relay when P2P is unavailable |
| Web console | Device directory, users, groups (port **21114**) |

This is the Control-style console techs use when NinjaOne is unavailable.

## Quick start (Docker Compose)

```bash
git clone https://github.com/Celeratec/eremote-server.git
cd eremote-server
mkdir -p data
docker compose pull
docker compose up -d
```

On Linux (EC2), [`docker-compose.yml`](docker-compose.yml) uses `network_mode: host`
(required for reliable Pro licensing). For lab-only port mapping, see
[`docker-compose.port-map.yml`](docker-compose.port-map.yml).

### Ports

| Port | Protocol | Description |
|------|----------|-------------|
| 21114 | TCP | Pro web console / API |
| 21115 | TCP | NAT type test |
| 21116 | TCP/UDP | ID registration / heartbeat |
| 21117 | TCP | Relay |
| 21118 | TCP | WebSocket |
| 21119 | TCP | WebSocket relay |

### Public key

```bash
cat data/id_ed25519.pub
```

### Console

- URL: `http://<server-ip>:21114` (put HTTPS in front for production)
- Default login (change immediately): `admin` / `test1234`
- Apply your Pro license in the console

### Client settings

Configure eRemote clients with:

1. **ID Server** — `your-server:21116` (or host only; client adds default port)
2. **Key** — contents of `data/id_ed25519.pub`
3. **API Server** — `https://your-server` or `http://your-server:21114`

## Branding (Cortalis / eRemote)

Pro images ship as RustDesk Server Pro. This repo brands:

- Web client via `branding/custom.txt` + `branding/icon.png` (mounted into `./data`)
- Console tab title / favicon / logo via `branding/apply-console-branding.sh` on hbbs start

See [docs/branding.md](docs/branding.md). Use the Pro **Custom Client** generator with the
same icon/logo for native eRemote installers.

## Documentation

- [EC2 deploy](docs/deploy-ec2.md)
- [OSS → Pro migration](docs/migrate-oss-to-pro.md)
- [Cutover drill (Ninja-down)](docs/cutover-drill.md)
- [Branding](docs/branding.md)
- [Setup notes](EREMOTE_SETUP.md)

## Legacy OSS build

Building hbbs/hbbr from this repository's Rust sources / Dockerfile is **legacy**.
Do not deploy the ECR OSS image to production after Pro cutover. The GitHub Actions
workflow that builds that image is retained only for historical/reference use until
removed.

## Related

- [eRemote client](https://github.com/Celeratec/eRemote)
- [RustDesk Server Pro docs](https://rustdesk.com/docs/en/self-host/rustdesk-server-pro/)

## License

RustDesk Server Pro is commercial software from RustDesk. This repository provides
Cortalis deployment configuration and documentation. See upstream Pro terms for the
server binaries. OSS sources remaining in-tree follow their original licenses (see
[LICENSE](LICENSE)).

---

**Maintained for Cortalis** — eRemote remote support platform  
Website: placeholder (update when Cortalis domain is live)

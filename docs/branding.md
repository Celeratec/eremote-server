# Branding eRemote Server Pro (Cortalis)

Official Pro images still ship as RustDesk Server Pro. We brand the deployment
as **eRemote** / **Cortalis** using supported hooks and light static overlays.

## What we can brand

| Surface | How |
|---------|-----|
| Self-hosted **web client** (`/web`) | `data/custom.txt` + `data/icon.png` (official Pro feature ≥ 1.7.2) |
| **Web console** name / tab title / favicon / logo | Overlay + string replace (`RustDesk Console` → `eRemote Console`) via `apply-console-branding.sh` |
| **Native clients** | Pro console → Custom Client generator (name, icon, logo, server/API) using eRemote assets |
| Docker / docs | This repo’s Compose + README |

## What we cannot fully re-skin

The console SPA chrome (menus, built-in copy) remains upstream RustDesk UI unless
RustDesk adds white-label console theming. Overlay covers title, favicon, and logo
assets only.

## Files

```
branding/
  custom.txt              # web client app-name=eRemote
  icon.png                # web client + custom-client source icon (shield)
  logo-horizontal.png     # Cortalis lockup for docs / custom client logo
  console/
    favicon.png
    logo.svg
    logo.png
  apply-console-branding.sh
```

## Apply on a running stack

Compose mounts `branding/` into hbbs and runs `apply-console-branding.sh` before
`hbbs` starts. After upgrades you can re-apply without restart:

```bash
docker exec eremote-hbbs sh /branding/apply-console-branding.sh
```

Verify:

- Console: http://127.0.0.1:21114 → tab title **eRemote Console**, Cortalis favicon
- Web client (if licensed): `/web` shows **eRemote** via `custom.txt`

## Custom client generator

In the Pro console, create Windows/macOS/Android custom clients with:

- Name: **eRemote**
- Icon / logo: upload `branding/icon.png` and `branding/logo-horizontal.png`
- ID / API / key: your Pro host

That is the primary tech-facing brand for installed endpoints.

## After Pro image upgrades

Re-run `apply-console-branding.sh` — image updates replace `/usr/share/rustdesk-server/static`.

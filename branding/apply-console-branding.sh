#!/bin/sh
# Patch Pro console static files inside the running hbbs container filesystem.
# Safe to re-run after image upgrades (hashes in index.html may change; we only
# rewrite title/favicon/logo paths that stay stable).

set -eu

STATIC="${STATIC_DIR:-/usr/share/rustdesk-server/static}"
BRAND="${BRAND_DIR:-/branding/console}"

if [ ! -d "$STATIC" ]; then
  echo "console static dir missing: $STATIC" >&2
  exit 0
fi

if [ -f "$BRAND/favicon.png" ]; then
  cp -f "$BRAND/favicon.png" "$STATIC/favicon.png"
fi
if [ -f "$BRAND/logo.svg" ]; then
  cp -f "$BRAND/logo.svg" "$STATIC/logo.svg"
fi
if [ -f "$BRAND/logo.png" ]; then
  cp -f "$BRAND/logo.png" "$STATIC/logo.png" 2>/dev/null || true
fi

if [ -f "$STATIC/index.html" ]; then
  # Title shown in the browser tab
  sed -i 's|<title>RustDesk Console</title>|<title>eRemote Console</title>|' "$STATIC/index.html" || true
  sed -i 's|<title>RustDesk</title>|<title>eRemote</title>|' "$STATIC/index.html" || true
fi

# Web client apple title if present
if [ -f "$STATIC/web/index.html" ]; then
  sed -i 's|content="RustDesk"|content="eRemote"|g' "$STATIC/web/index.html" || true
  sed -i 's|<title>.*</title>|<title>eRemote</title>|' "$STATIC/web/index.html" || true
fi

echo "eRemote console branding applied"

#!/bin/sh
# Patch Pro console static files inside the running hbbs container filesystem.
# Safe to re-run after image upgrades (asset hashes may change; we rewrite
# stable branding strings and logo/favicon files).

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

# Rename console product strings everywhere they appear in HTML/JS.
# (Pro SPA hardcodes "RustDesk Console" in bundles; replace in place.)
find "$STATIC" \( -name '*.html' -o -name '*.js' \) -type f 2>/dev/null | while read -r f; do
  # Prefer busybox/gnu sed -i without backup
  sed -i \
    -e 's/RustDesk Console/eRemote Console/g' \
    -e 's/<title>RustDesk<\/title>/<title>eRemote<\/title>/g' \
    -e 's/content="RustDesk"/content="eRemote"/g' \
    "$f" 2>/dev/null || true
done

echo "eRemote console branding applied"

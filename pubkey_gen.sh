#!/bin/sh
set -eu

IFACE="${IFACE:-eth0}"
IP="$(ip -4 addr show dev "$IFACE" | awk '/inet /{print $2}' | cut -d/ -f1 | head -n1)"
if [ -z "$IP" ]; then
  echo "Could not determine IPv4 for interface: $IFACE" >&2
  ip -4 -br addr >&2 || true
  exit 1
fi

KEY="$(tr -d '\r\n' < /data/id_ed25519.pub)"

mkdir -p /site

NEW_CFG="$(cat <<EOF
RustDesk LAN Setup
ID Server: ${IP}:21116
Relay Server: ${IP}:21117
Key: ${KEY}
EOF
)"

# If config.txt exists and is identical, skip regen
if [ -f /site/config.txt ] && [ "$(cat /site/config.txt)" = "$NEW_CFG" ] && [ -f /site/qr.svg ]; then
  echo "No changes detected; keeping existing /site/config.txt and /site/qr.svg"
  exit 0
fi

printf "%s\n" "$NEW_CFG" > /site/config.txt

export SERVER_URL="http://${IP}/"
python - <<'PY'
import os, segno
url = os.environ["SERVER_URL"]
segno.make(url, error='M').save("/site/qr.svg", scale=8, border=2)
print("Wrote /site/qr.svg")
PY

echo "Generated /site/config.txt and /site/qr.svg using ${IFACE} IP ${IP}"

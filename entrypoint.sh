#!/bin/sh
# Generates the xray config from environment variables at container start.
#   UUID    - VLESS client id (set in Cloady Settings -> Environment, never in this repo)
#   WS_PATH - WebSocket path, default /ray
#   PORT    - listen port, default 3000 (Cloady default)
set -e
UUID="${UUID:?environment variable UUID is required}"
WS_PATH="${WS_PATH:-/ray}"
PORT="${PORT:-3000}"

cat > /etc/xray-config.json <<EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    {
      "port": ${PORT},
      "protocol": "vless",
      "settings": {
        "clients": [{ "id": "${UUID}" }],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": { "path": "${WS_PATH}" }
      }
    }
  ],
  "outbounds": [{ "protocol": "freedom" }]
}
EOF

exec /usr/local/bin/xray run -config /etc/xray-config.json

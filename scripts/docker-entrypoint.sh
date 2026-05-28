#!/bin/sh
set -e

# Capture runtime UID/GID from environment variables, defaulting to 1000
PUID=${USER_UID:-1000}
PGID=${USER_GID:-1000}

# Adjust the node user's UID/GID if they differ from the runtime request
# and fix volume ownership only when a remap is needed
changed=0

if [ "$(id -u node)" -ne "$PUID" ]; then
    echo "Updating node UID to $PUID"
    usermod -o -u "$PUID" node
    changed=1
fi

if [ "$(id -g node)" -ne "$PGID" ]; then
    echo "Updating node GID to $PGID"
    groupmod -o -g "$PGID" node
    usermod -g "$PGID" node
    changed=1
fi

if [ "$changed" = "1" ]; then
    chown -R node:node /paperclip
fi

# Synthesize instance config.json from env vars if missing, so CLI tools
# like `paperclipai auth bootstrap-ceo` work on container deployments
# (which start the server directly from env without running `onboard`).
INSTANCE_ID="${PAPERCLIP_INSTANCE_ID:-default}"
INSTANCE_DIR="/paperclip/instances/${INSTANCE_ID}"
CONFIG_PATH="${INSTANCE_DIR}/config.json"
if [ ! -s "$CONFIG_PATH" ] && [ -n "$DATABASE_URL" ]; then
    mkdir -p "$INSTANCE_DIR"
    DEPLOYMENT_MODE="${PAPERCLIP_DEPLOYMENT_MODE:-authenticated}"
    DEPLOYMENT_EXPOSURE="${PAPERCLIP_DEPLOYMENT_EXPOSURE:-private}"
    PUBLIC_URL="${PAPERCLIP_PUBLIC_URL:-http://localhost:${PORT:-3100}}"
    NOW="$(date -u +%Y-%m-%dT%H:%M:%S.000Z)"
    # JSON-escape DATABASE_URL and PUBLIC_URL (backslash + double-quote)
    DB_ESC=$(printf '%s' "$DATABASE_URL" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g')
    URL_ESC=$(printf '%s' "$PUBLIC_URL" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g')
    cat > "$CONFIG_PATH" <<EOF
{
  "\$meta": { "version": 1, "updatedAt": "${NOW}", "source": "onboard" },
  "database": {
    "mode": "postgres",
    "connectionString": "${DB_ESC}",
    "embeddedPostgresDataDir": "${INSTANCE_DIR}/db",
    "embeddedPostgresPort": 54329,
    "backup": { "enabled": true, "intervalMinutes": 60, "retentionDays": 7, "dir": "${INSTANCE_DIR}/data/backups" }
  },
  "logging": { "mode": "file", "logDir": "${INSTANCE_DIR}/logs" },
  "server": {
    "deploymentMode": "${DEPLOYMENT_MODE}",
    "exposure": "${DEPLOYMENT_EXPOSURE}",
    "bind": "lan",
    "host": "0.0.0.0",
    "port": ${PORT:-3100},
    "allowedHostnames": [],
    "serveUi": true
  },
  "telemetry": { "enabled": true },
  "auth": { "baseUrlMode": "explicit", "publicBaseUrl": "${URL_ESC}", "disableSignUp": false },
  "storage": {
    "provider": "local_disk",
    "localDisk": { "baseDir": "${INSTANCE_DIR}/data/storage" },
    "s3": { "bucket": "paperclip", "region": "us-east-1", "prefix": "", "forcePathStyle": false }
  },
  "secrets": {
    "provider": "local_encrypted",
    "strictMode": false,
    "localEncrypted": { "keyFilePath": "${INSTANCE_DIR}/secrets/master.key" }
  }
}
EOF
    chown -R node:node "$INSTANCE_DIR"
    echo "Synthesized ${CONFIG_PATH} from environment (deploymentMode=${DEPLOYMENT_MODE})"
fi

exec gosu node "$@"

#!/bin/sh
set -e

: "${OPENROUTER_API_KEY:?Set OPENROUTER_API_KEY as an environment variable in Render}"

MODEL="${ZEROCLAW_MODEL:-openrouter/auto}"
PORT="${PORT:-3000}"

CONFIG_DIR="/zeroclaw-data/.zeroclaw"
CONFIG_FILE="$CONFIG_DIR/config.toml"

mkdir -p "$CONFIG_DIR"

# Regenerated on every boot from env vars set in Render's dashboard.
# Render's free tier has no persistent disk, so baking config at build
# time would mean rebuilding the image to change the key or model --
# writing it at startup means changing an env var and restarting is enough.
cat > "$CONFIG_FILE" <<EOF
workspace_dir = "/zeroclaw-data/workspace"
config_path = "$CONFIG_FILE"
api_key = "$OPENROUTER_API_KEY"
default_provider = "openrouter"
default_model = "$MODEL"
default_temperature = 0.7

[gateway]
port = $PORT
host = "0.0.0.0"
allow_public_bind = true
EOF

echo "Starting ZeroClaw — provider=openrouter model=$MODEL port=$PORT"
exec zeroclaw "$@"

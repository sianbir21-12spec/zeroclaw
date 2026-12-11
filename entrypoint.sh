#!/bin/sh
set -e

: "${OPENROUTER_API_KEY:?Set OPENROUTER_API_KEY as an environment variable in Render}"

MODEL="${ZEROCLAW_MODEL:-openrouter/auto}"
PORT="${PORT:-3000}"

CONFIG_DIR="/zeroclaw-data/.zeroclaw"
CONFIG_FILE="$CONFIG_DIR/config.toml"

mkdir -p "$CONFIG_DIR" /zeroclaw-data/data /zeroclaw-data/workspace

cat > "$CONFIG_FILE" <<CONFIG_EOF
schema_version = 4

[gateway]
port = $PORT
host = "0.0.0.0"
allow_public_bind = true
require_pairing = false

[providers.models.openrouter.default]
api_key = "$OPENROUTER_API_KEY"
model = "$MODEL"
temperature = 0.7

[agents.default]
model_provider = "openrouter.default"
risk_profile = "default"
runtime_profile = "default"

[runtime_profiles.default]

[risk_profiles.default]
level = "supervised"
auto_approve = ["file_read", "file_write", "file_edit", "memory_recall", "memory_store", "web_search_tool", "web_fetch", "calculator", "glob_search", "content_search", "image_info", "weather"]
CONFIG_EOF

echo "Starting ZeroClaw — provider=openrouter model=$MODEL port=$PORT (pairing disabled)"
exec zeroclaw "$@"

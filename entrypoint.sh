#!/bin/sh
set -eu

: "${OPENROUTER_API_KEY:?Set OPENROUTER_API_KEY in the Render Environment settings}"

MODEL="${ZEROCLAW_MODEL:-openrouter/auto}"
PORT="${PORT:-3000}"

# Keep environment-provided values from becoming invalid TOML or shell input.
case "$MODEL" in
  ""|*[!A-Za-z0-9._:/-]*)
    echo "Invalid ZEROCLAW_MODEL. Use a model ID containing only letters, numbers, ., _, :, / or -." >&2
    exit 2
    ;;
esac
case "$PORT" in
  ""|*[!0-9]*)
    echo "Render PORT must be a numeric port." >&2
    exit 2
    ;;
esac

CONFIG_DIR="/zeroclaw-data/.zeroclaw"
CONFIG_FILE="$CONFIG_DIR/config.toml"
mkdir -p "$CONFIG_DIR" /zeroclaw-data/data /zeroclaw-data/workspace

# ZeroClaw v4 config schema. Keep the API key out of the file and bridge the
# Render secret into the provider's typed config field using ZeroClaw's
# documented ZEROCLAW_<dotted_path_with_double_underscores> convention.
cat > "$CONFIG_FILE" <<EOF
schema_version = 4

[gateway]
port = $PORT
host = "0.0.0.0"
allow_public_bind = true
require_pairing = true

[providers.models.openrouter.default]
api_key = ""
model = "$MODEL"
temperature = 0.7

[agents.default]
model_provider = "openrouter.default"
risk_profile = "default"
runtime_profile = "default"

[runtime_profiles.default]

[risk_profiles.default]
level = "supervised"
EOF

export ZEROCLAW_providers__models__openrouter__default__api_key="$OPENROUTER_API_KEY"
export ZEROCLAW_DATA_DIR="/zeroclaw-data/data"

echo "Starting ZeroClaw gateway — provider=openrouter model=$MODEL port=$PORT"
exec zeroclaw "$@"

#!/bin/sh
set -eu

API_URL="${API_URL:-http://localhost:8000}"
SAFE_URL=$(printf '%s' "$API_URL" | sed 's/\\/\\\\/g; s/"/\\"/g')

printf 'window.APP_CONFIG = { API_URL: "%s" };\n' "$SAFE_URL" > /tmp/config.js
echo "40-config.sh : API_URL = $SAFE_URL"

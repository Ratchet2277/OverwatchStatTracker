#!/bin/sh
set -eu

api_base_url=${API_BASE_URL:-/api}
printf '{\n  "apiBaseUrl": "%s"\n}\n' "$api_base_url" > /usr/share/nginx/html/config.json

exec nginx -g 'daemon off;'
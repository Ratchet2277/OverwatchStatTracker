#!/usr/bin/env bash
set -euo pipefail

openapi_url="${OPENAPI_URL:-http://api:8080/api/openapi/v1.json}"
poll_interval="${OPENAPI_POLL_SECONDS:-3}"
last_hash=""
spec_file="/tmp/overwatch-openapi.json"

while true; do
  if curl --fail --silent --show-error "$openapi_url" --output "$spec_file" 2>/dev/null; then
    spec_hash="$(sha256sum "$spec_file" /workspace/front/openapi-generator.yaml /workspace/scripts/generate-api-client.sh | sha256sum | cut -d ' ' -f 1)"
    if [[ "$spec_hash" != "$last_hash" ]]; then
      printf 'OpenAPI contract changed; regenerating Dart models.\n'
      if OPENAPI_SPEC_FILE="$spec_file" \
        OPENAPI_GENERATOR_JAR="${OPENAPI_GENERATOR_JAR:-/opt/openapi-generator-cli.jar}" \
        bash /workspace/scripts/generate-api-client.sh; then
        last_hash="$spec_hash"
      else
        printf 'Dart model generation failed; retrying after the next poll.\n' >&2
      fi
    fi
  fi
  sleep "$poll_interval"
done
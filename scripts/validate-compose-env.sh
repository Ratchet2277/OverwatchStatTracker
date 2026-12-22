#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

python3 - <<'PY'
import json
import os
import re
import subprocess
from pathlib import Path

root = Path.cwd()
env_path = root / ".env.example"
compose_files = [root / "docker-compose.yml", root / "docker-compose.dev.yml"]
mapping = {
    "TRACKER_DB_CONNECTION_STRING": "ConnectionStrings__TrackerDB",
    "DATABASE_AUTO_MIGRATE": "Database__AutoMigrate",
    "DATABASE_SEED": "Database__Seed",
    "OPENAPI_ENABLED": "OpenApi__Enabled",
    "CORS_ALLOWED_ORIGINS": "Cors__AllowedOrigins",
    "AUTH_JWT_SIGNING_KEY": "Auth__Jwt__SigningKey",
    "AUTH_JWT_ISSUER": "Auth__Jwt__Issuer",
    "AUTH_JWT_ACCESS_TOKEN_MINUTES": "Auth__Jwt__AccessTokenMinutes",
    "AUTH_JWT_REFRESH_TOKEN_DAYS": "Auth__Jwt__RefreshTokenDays",
    "AUTH_LOCAL_ENABLED": "Auth__Local__Enabled",
    "AUTH_LOCAL_ALLOW_REGISTRATION": "Auth__Local__AllowRegistration",
    "AUTH_ADMIN_EMAIL": "Auth__Admin__Email",
    "AUTH_ADMIN_PASSWORD": "Auth__Admin__Password",
    "AUTH_OIDC_ENABLED": "Auth__Oidc__Enabled",
    "AUTH_OIDC_AUTHORITY": "Auth__Oidc__Authority",
    "AUTH_OIDC_CLIENT_ID": "Auth__Oidc__ClientId",
    "AUTH_OIDC_CLIENT_SECRET": "Auth__Oidc__ClientSecret",
    "AUTH_OIDC_SCOPES": "Auth__Oidc__Scopes",
    "AUTH_OIDC_GROUPS_CLAIM": "Auth__Oidc__GroupsClaim",
    "AUTH_OIDC_ADMIN_GROUP": "Auth__Oidc__AdminGroup",
    "AUTH_OIDC_DISPLAY_NAME": "Auth__Oidc__DisplayName",
    "AUTH_ALLOWED_REDIRECT_URIS": "Auth__AllowedRedirectUris",
    "APP_PUBLIC_URL": "App__PublicUrl",
}

env_keys = set()
for line_number, line in enumerate(env_path.read_text().splitlines(), start=1):
    line = line.strip()
    if not line or line.startswith("#"):
        continue
    key, separator, value = line.partition("=")
    if not separator:
        raise SystemExit(f"{env_path}:{line_number}: expected KEY=value")
    if not re.fullmatch(r"[A-Z][A-Z0-9_]*", key):
        raise SystemExit(f"{env_path}:{line_number}: {key!r} is not UPPER_SNAKE_CASE")
    if key in env_keys:
        raise SystemExit(f"{env_path}:{line_number}: duplicate key {key}")
    env_keys.add(key)

if set(mapping) - env_keys:
    raise SystemExit(f"Missing .env.example keys: {', '.join(sorted(set(mapping) - env_keys))}")

referenced = set()
for compose_file in compose_files:
    text = compose_file.read_text()
    for match in re.finditer(r"(?<!\$)\$\{([A-Za-z_][A-Za-z0-9_]*)(?::-[^}]*)?\}", text):
        key = match.group(1)
        if not re.fullmatch(r"[A-Z][A-Z0-9_]*", key):
            raise SystemExit(f"{compose_file.name}: {key!r} is not UPPER_SNAKE_CASE")
        referenced.add(key)
        has_default = ":-" in match.group(0)
        if not has_default and key not in env_keys:
            raise SystemExit(f"{compose_file.name}: {key} has no .env.example value or Compose default")

unused = env_keys - referenced
if unused:
    raise SystemExit(f".env.example keys are not used by Compose: {', '.join(sorted(unused))}")

def compose_environment():
    command = ["docker", "compose", "--env-file", str(env_path), "-f", str(compose_files[0]), "config", "--environment"]
    compose_env = os.environ.copy()
    for key in env_keys:
        compose_env.pop(key, None)
    result = subprocess.run(command, cwd=root, env=compose_env, check=True, capture_output=True, text=True)
    resolved = {}
    for line in result.stdout.splitlines():
        key, separator, value = line.partition("=")
        if separator:
            resolved[key] = value
    missing = env_keys - set(resolved)
    if missing:
        raise SystemExit(f"Compose could not resolve .env.example keys: {', '.join(sorted(missing))}")
    return {key: resolved[key] for key in env_keys}

values = compose_environment()

compose_env = os.environ.copy()
for key in values:
    compose_env.pop(key, None)

def compose_config(files):
    command = ["docker", "compose", "--env-file", str(env_path)]
    for compose_file in files:
        command.extend(["-f", str(compose_file)])
    command.extend(["config", "--format", "json"])
    result = subprocess.run(command, cwd=root, env=compose_env, check=True, capture_output=True, text=True)
    return json.loads(result.stdout)

production = compose_config(compose_files[:1])
production_api = production["services"]["api"]["environment"]
if production_api.get("ASPNETCORE_ENVIRONMENT") != values["ASPNETCORE_ENVIRONMENT"]:
    raise SystemExit("Production Compose did not pass ASPNETCORE_ENVIRONMENT to the API")
for env_key, api_key in mapping.items():
    if production_api.get(api_key) != values[env_key]:
        raise SystemExit(f"Production Compose did not map {env_key} to {api_key}")

for key in ("POSTGRES_DB", "POSTGRES_USER", "POSTGRES_PASSWORD"):
    if production["services"]["postgres"]["environment"].get(key) != values[key]:
        raise SystemExit(f"Production Compose did not pass {key} to PostgreSQL")
if production["services"]["front"]["environment"].get("API_BASE_URL") != values["API_BASE_URL"]:
    raise SystemExit("Production Compose did not pass API_BASE_URL to the front")
if not any(port.get("published") == values["FRONT_PORT"] for port in production["services"]["front"].get("ports", [])):
    raise SystemExit("Production Compose did not publish FRONT_PORT for the front")

development = compose_config(compose_files)
development_api = development["services"]["api"]["environment"]
overrides = {
    "ConnectionStrings__TrackerDB": (
        f"Host=postgres;Port=5432;Database={values['POSTGRES_DB']};"
        f"Username={values['POSTGRES_USER']};Password={values['POSTGRES_PASSWORD']};GSS Encryption Mode=Disable"
    ),
    "OpenApi__Enabled": "true",
    "Cors__AllowedOrigins": "http://localhost:5001;http://127.0.0.1:5001",
    "Auth__Local__Enabled": "true",
    "Auth__Local__AllowRegistration": "true",
    "Auth__Oidc__Enabled": "false",
    "ASPNETCORE_ENVIRONMENT": "Development",
}
for env_key, api_key in mapping.items():
    expected = values[env_key]
    if api_key in overrides:
        expected = overrides[api_key]
    if development_api.get(api_key) != expected:
        raise SystemExit(f"Development Compose did not map/override {env_key} as expected for {api_key}")
for api_key, expected in overrides.items():
    if development_api.get(api_key) != expected:
        raise SystemExit(f"Development Compose override for {api_key} is incorrect")
if not any(port.get("published") == values["API_PORT"] for port in development["services"]["api"].get("ports", [])):
    raise SystemExit("Development Compose did not publish API_PORT for the API")

print("Compose .env naming and production/development environment mappings are valid.")
PY
#!/usr/bin/env bash
set -euo pipefail
set +x

: "${DOCKERHUB_NAMESPACE:?Compte Docker Hub requis}"
: "${RELEASE_TAG:?Tag publié requis}"
: "${DB_PASSWORD:?Mot de passe PostgreSQL requis}"

export FRONTEND_IMAGE="$DOCKERHUB_NAMESPACE/tp-deploiement-frontend"
export BACKEND_IMAGE="$DOCKERHUB_NAMESPACE/tp-deploiement-backend"
export FRONTEND_TAG="$RELEASE_TAG" BACKEND_TAG="$RELEASE_TAG"
export HTTP_PORT=${HTTP_PORT:-8088}

if [[ -n ${REGISTRY_TOKEN:-} ]]; then
    export DOCKER_CONFIG
    DOCKER_CONFIG=$(mktemp -d)
    trap 'rm -rf -- "$DOCKER_CONFIG"' EXIT
    printf '%s' "$REGISTRY_TOKEN" | docker login --username "${REGISTRY_USER:?}" --password-stdin
fi

compose=(docker compose --project-name tp-deploiement)
"${compose[@]}" pull
"${compose[@]}" up -d --wait --wait-timeout 120
response=$("${compose[@]}" exec -T frontend python3 - <<'PY'
import time
from urllib.error import URLError
from urllib.request import urlopen

for attempt in range(6):
    try:
        with urlopen("http://127.0.0.1:8080/api/status", timeout=8) as reply:
            print(reply.read().decode())
        break
    except (URLError, TimeoutError):
        if attempt == 5:
            raise
        time.sleep(1)
PY
)
printf '%s\n' "$response" | grep -F "\"version\":\"$RELEASE_TAG\""
printf '%s\n' "$response" | grep -qF '"database":"connected"'

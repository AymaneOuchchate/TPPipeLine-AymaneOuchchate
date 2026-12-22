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
response=$(curl --fail --silent --show-error --retry 5 --retry-connrefused "http://127.0.0.1:$HTTP_PORT/api/status")
printf '%s\n' "$response" | grep -F "\"version\":\"$RELEASE_TAG\""
printf '%s\n' "$response" | grep -qF '"database":"connected"'

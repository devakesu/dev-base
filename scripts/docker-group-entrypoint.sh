#!/usr/bin/env bash
set -euo pipefail

DOCKER_SOCKET="${DOCKER_HOST_SOCKET:-/var/run/docker.sock}"

if [ -S "$DOCKER_SOCKET" ]; then
    DOCKER_GID="$(stat -c '%g' "$DOCKER_SOCKET")"
    if ! getent group "$DOCKER_GID" >/dev/null 2>&1; then
        groupadd --gid "$DOCKER_GID" docker-host 2>/dev/null || true
    fi
fi

exec runuser -u vscode -- "$@"

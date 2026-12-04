#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-flutter}" # "base" or "flutter"
FORCE="${2:-}"

if ! command -v docker >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
    echo "⚠️ Docker is not running; skipping base image check." >&2
    exit 0
fi

if [ "$FORCE" = "--force" ] || ! docker image inspect devakesu-base:24.04 >/dev/null 2>&1; then
    echo "🔨 Building shared base image devakesu-base:24.04..."
    docker build -t devakesu-base:24.04 -f "$SCRIPT_DIR/base/Dockerfile" "$SCRIPT_DIR"
fi

if [ "$TARGET" = "flutter" ]; then
    if [ "$FORCE" = "--force" ] || ! docker image inspect devakesu-flutter-base:24.04 >/dev/null 2>&1; then
        echo "🔨 Building shared Flutter/Android base image devakesu-flutter-base:24.04..."
        docker build -t devakesu-flutter-base:24.04 -f "$SCRIPT_DIR/flutter/Dockerfile" "$SCRIPT_DIR"
    fi
fi

# dev-base

Shared, SHA-256 pinned DevContainer base images for:
- `ghcr.io/devakesu/dev-base:24.04` (`linux/amd64`, `linux/arm64` — Ubuntu 24.04 + Node 26 + npm 12 + Python 3 + `uv` + Docker CLI + `gh` + `glab` + `supabase` + `infisical` + `firebase-tools` + `sentry`)
- `ghcr.io/devakesu/dev-flutter-base:24.04` (`linux/amd64` — extends `dev-base:24.04` + JDK 21 + Android SDK + Flutter 3.50.1 + Chrome; runs via Rosetta 2 on Apple Silicon macOS)

## Cross-Platform Usage
- **Windows:** Open repo via WSL2 + VS Code Remote - WSL → **Reopen in Container**.
- **Linux / macOS (Intel & Apple Silicon):** Clone any project repo and run **Reopen in Container** (Docker Desktop / OrbStack / Colima).

## Publishing & Hash Pinning
1. Push this repo as a public repository `devakesu/dev-base` on GitHub & GitLab.
2. Once `.github/workflows/publish.yml` completes, mark both GHCR packages (`dev-base`, `dev-flutter-base`) **Public** in GitHub Package Settings.
3. Pin the printed `@sha256:...` digest in each project's `.devcontainer/Dockerfile` (`FROM ghcr.io/devakesu/dev-flutter-base:24.04@sha256:...`) and remove `"initializeCommand"` from `devcontainer.json` so any single-repo clone works standalone on any machine.

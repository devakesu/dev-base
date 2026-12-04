# 🐳 dev-base

![dev-base Banner](assets/dev-base-banner.png)

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
[![Publish Base Images](https://github.com/devakesu/dev-base/actions/workflows/publish.yml/badge.svg)](https://github.com/devakesu/dev-base/actions/workflows/publish.yml)
[![CI](https://github.com/devakesu/dev-base/actions/workflows/ci.yml/badge.svg)](https://github.com/devakesu/dev-base/actions/workflows/ci.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/devakesu/dev-base/badge)](https://scorecard.dev/viewer/?uri=github.com/devakesu/dev-base)
[![SLSA Level 3](https://slsa.dev/images/gh-badge-level3.svg)](https://slsa.dev)
[![Attestations](https://img.shields.io/badge/Attestations-View-brightgreen?logo=github)](https://github.com/devakesu/dev-base/attestations)

Shared, strictly **SHA-256 pinned**, Sigstore-signed DevContainer base images built on Ubuntu 24.04 (`noble`). Designed so any developer cloning a project on **Windows (WSL2)**, **native Linux**, or **macOS (Intel & Apple Silicon)** gets an identical, reproducible environment without duplicating multi-gigabyte SDK layers across projects.

---

## 🏗️ Architecture

```text
mcr.microsoft.com/devcontainers/base:ubuntu-24.04@sha256:...
  └── ghcr.io/devakesu/dev-base:24.04              (linux/amd64 + linux/arm64)
        ├── Node.js 26 + npm 12 + Python 3 + uv
        ├── Docker CLI + buildx + compose + docker-mcp
        ├── gh + glab + supabase + infisical + firebase-tools + sentry
        ├── Multi-IDE symlinks & shared init helper (/usr/local/bin/dev-init-common.sh)
        │
        └── ghcr.io/devakesu/dev-flutter-base:24.04 (linux/amd64; Rosetta 2 on Apple Silicon)
              ├── OpenJDK 21 + Android SDK (platforms 34/35/36 + build-tools)
              ├── Flutter 3.50.1 (precache --android --linux)
              └── Google Chrome + Linux GTK desktop dependencies
```

### 📦 Published GHCR Images

| Image | Platforms | Registry Reference |
| --- | --- | --- |
| **`dev-base`** | `linux/amd64`, `linux/arm64` | `ghcr.io/devakesu/dev-base:24.04` |
| **`dev-flutter-base`** | `linux/amd64` | `ghcr.io/devakesu/dev-flutter-base:24.04` |

> 🔒 **Pinning by immutable digest:** Downstream projects should always pin `FROM ...@sha256:<DIGEST>` rather than a mutable tag. Retrieve the latest signed digest at any time with:
>
> ```bash
> docker buildx imagetools inspect ghcr.io/devakesu/dev-base:24.04 --format '{{.Manifest.Digest}}'
> docker buildx imagetools inspect ghcr.io/devakesu/dev-flutter-base:24.04 --format '{{.Manifest.Digest}}'
> ```
>
> 🤖 Dependabot (`package-ecosystem: "docker"`) automatically opens PRs to bump `@sha256:...` digests in downstream repositories.
>
> 💡 **Why `dev-flutter-base` targets `linux/amd64`:** Google's official Android SDK `build-tools`/`platform-tools` (`aapt2`, `adb`) and Flutter Linux stable release bundles ship `x86_64` binaries. On Apple Silicon Macs, Docker Desktop / OrbStack runs `linux/amd64` cleanly via Rosetta 2, while `dev-base` runs natively on both `amd64` and `arm64`.

---

## 🛠️ Included Toolchains & Verification

Every upstream base image, APT GPG key, tarball, CLI binary, and GitHub Action is strictly verified by SHA-256 checksum or full commit SHA:

### 🧱 `dev-base:24.04`

- **OS & Runtimes:** Ubuntu `24.04` (`noble`), `Node.js 26` + `npm 12.2.2`, `Python 3.12`, `uv 0.13.12`
- **CLIs & Tools:** `gh`, `glab 1.135.0`, `supabase 3.5.0`, `infisical 0.45.17`, `firebase-tools 15.36.0`, `sentry-cli 3.8.2`, `docker-ce-cli`, `docker-buildx-plugin`, `docker-compose-plugin`, `docker-mcp v0.44.3`, `ripgrep`, `fd-find`, `shellcheck`, `direnv`, `jq`, `postgresql-client`, `redis-tools`, `socat`
- **MCP & IDE Helpers:** `github-mcp-server v2.3.0`, `redis-mcp-server 0.5.1`, `ui-ux-pro-max-cli 2.15.0`, `/usr/local/bin/dev-init-common.sh`, `/usr/local/bin/github-mcp-server`

### 📱 `dev-flutter-base:24.04`

- Everything in `dev-base:24.04`
- **Java & Browser:** `openjdk-21-jdk-headless`, `google-chrome-stable` (`--no-sandbox` wrapper for containers)
- **Android SDK (`/opt/android-sdk`):** `commandlinetools` (`16111833`), `platform-tools`, `platforms;android-34/35/36`, `build-tools;28.0.3,34.0.0,35.0.0,36.0.0,36.1.0`
- **Flutter SDK (`/opt/flutter`):** Flutter `3.50.1` (`stable`), pre-cached for Android & Linux Desktop
- **State Isolation Env Vars:** `ANDROID_USER_HOME=/home/vscode/.android`, `GRADLE_USER_HOME=/home/vscode/.gradle`, `PUB_CACHE=/home/vscode/.pub-cache`

---

## 🚀 Quick Start in Downstream Projects

### 1. 📄 Project `.devcontainer/Dockerfile`

Use `dev-base` for Node/Web/Python stacks, or `dev-flutter-base` for Flutter/Mobile stacks, and only install stack-specific extras on top:

```dockerfile
# syntax=docker/dockerfile:1@sha256:4edf897a3ffa55b89f906fc8cc78afdb3f1834cc9c7083565e611a8a7d5fe99e
FROM ghcr.io/devakesu/dev-flutter-base:24.04@sha256:<SHA256_DIGEST>

USER root
COPY --chown=vscode:vscode --chmod=755 init_workspace.sh /home/vscode/init_workspace.sh
RUN sed -i 's/\r$//' /home/vscode/init_workspace.sh

USER vscode
WORKDIR /workspaces/my-project
CMD ["sleep", "infinity"]
```

### 2. 💾 Recommended Volume Separation (Zero Cross-Contamination)

| Path | Volume Scope | Purpose |
| --- | --- | --- |
| `/home/vscode/.pub-cache`, `.gradle`, `.npm`, `.cache/pip`, `.cache/uv`, `go/pkg` | Shared (`devhub-*`) | Shared download/package caches stored once across projects |
| `/home/vscode/.vscode-server/extensions` | Shared (`devhub-vscode-extensions`) | Shared across VS Code, Antigravity, and Cursor via symlinks |
| `/home/vscode/.android`, `<client>/.dart_tool`, `<client>/build`, `.venv` | Per-project | Prevents Gradle/Dart lock contention and ADB key collisions |
| `/home/vscode/.config` (`gh`, `glab`, `supabase`, `infisical`) | Container-local (never shared) | Strictly isolates credentials and active auth sessions per project |

### 3. 💻 Platform Notes

- **🪟 Windows:** Open repositories via **WSL2 + VS Code Remote - WSL**, then run **Dev Containers: Reopen in Container**.
- **🐧 Linux / 🍎 macOS:** Clone any project repository directly and run **Dev Containers: Reopen in Container** (avoid Linux-only `/tmp/.X11-unix` bind-mounts in `devcontainer.json` so macOS containers start cleanly).

---

## 🔐 Supply-Chain Verification

Both images are signed with keyless Sigstore `cosign` and backed by GitHub SLSA Level 3 build provenance attestations and SBOMs:

```bash
# Verify keyless Cosign signature
cosign verify \
  --certificate-identity-regexp="^https://github.com/devakesu/dev-base/.github/workflows/" \
  --certificate-oidc-issuer="https://token.actions.githubusercontent.com" \
  ghcr.io/devakesu/dev-base:24.04@sha256:<SHA256_DIGEST>

# Verify GitHub SLSA provenance attestation
gh attestation verify oci://ghcr.io/devakesu/dev-flutter-base:24.04@sha256:<SHA256_DIGEST> \
  --owner devakesu
```

---

## 🧪 Local Build & Maintenance

```bash
# Build both base images locally without waiting on GHCR
bash ensure-bases.sh flutter --force
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for hash-pinning rules and [SECURITY.md](SECURITY.md) for vulnerability disclosure.

---

## 📄 License

This project is licensed under the **[GNU General Public License v3.0](LICENSE)**.

---

## 👨‍💻 Maintainer

Devanarayanan

- 🌐 Website: [devakesu.com](https://www.devakesu.com)
- 📧 Email: [fusion@devakesu.com](mailto:fusion@devakesu.com)
- 🐙 GitHub: [@devakesu](https://github.com/devakesu)
- 🦊 GitLab: [@devakesu](https://gitlab.com/devakesu)
- 💖 Sponsor: [Razorpay](https://rzp.io/rzp/devakesu)

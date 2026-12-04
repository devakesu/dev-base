# Contributing to dev-base

Contributions are welcome! Because downstream development containers depend directly on `dev-base`, all changes must adhere to strict reproducibility and security requirements.

## Rules for Pull Requests

1. **Pin Everything by Hash:**
   - Base images must use `@sha256:...` digests.
   - Downloaded tarballs, binaries, and APT GPG keys must be verified with `sha256sum -c -`.
   - Third-party GitHub Actions must be pinned to full 40-character commit SHAs.
   - Package installs (`npm`, `uv tool`) must pin explicit versions.
2. **Preserve Multi-Arch Support:** Keep `amd64` and `arm64` cases synchronized in `base/Dockerfile`.
3. **Sign Your Commits:** Configure SSH or GPG commit signing (`git commit -S`).
4. **Validate Before Pushing:**
   ```bash
   shellcheck ensure-bases.sh scripts/*.sh
   docker build -f base/Dockerfile -t dev-base:test .
   ```

## Workflow

1. Fork or branch from `main`.
2. Make focused, minimal changes.
3. Ensure all CI checks (`ci.yml`) pass on your pull request.

## Summary

<!-- Describe what changed in base/Dockerfile, flutter/Dockerfile, scripts, or workflows -->

## Supply-Chain Checklist

- [ ] Any new base image, tarball, binary, or GPG key is verified via SHA-256 checksum
- [ ] Any GitHub Action reference is pinned to a full 40-character commit SHA
- [ ] `amd64` and `arm64` blocks in `base/Dockerfile` are synchronized
- [ ] Shell scripts pass `bash -n` and `shellcheck`
- [ ] Commits are cryptographically signed (`git commit -S`)

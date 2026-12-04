# Security Policy

## Reporting Security Vulnerabilities

If you discover a security vulnerability in `dev-base`, please report it privately:

- **Email:** [fusion@devakesu.com](mailto:fusion@devakesu.com)
- **GitHub Private Vulnerability Reporting:** [Security Advisories](https://github.com/devakesu/dev-base/security/advisories/new)

Please include a description of the issue, affected image/layer or script, reproduction steps, and any suggested remediation.

## Supply-Chain Security Controls

Because downstream DevContainers inherit directly from these base images, `dev-base` enforces:

1. **Strict Hash Pinning:** Every upstream base image (`@sha256:...`), APT repository GPG keyring, release tarball, binary download, and GitHub Action (40-character commit SHA) is verified via SHA-256 checksums or immutable digests.
2. **Signed Container Images:** Published GHCR images are signed with keyless Sigstore `cosign` (`OIDC`) and verified in CI immediately after signing.
3. **SLSA Level 3 Provenance & SBOM:** Every publish run generates an SPDX SBOM and pushes GitHub build provenance attestations (`actions/attest-build-provenance`).
4. **Hardened CI Runners:** Workflows run with minimal `GITHUB_TOKEN` permissions (`contents: read`), `persist-credentials: false`, and `step-security/harden-runner`.
5. **Signed Git History:** Commits and release tags are cryptographically signed with SSH (`gpg.format = ssh`).

# Trivy policy files

## `upstream-mirror.trivyignore`

Documents **accepted-risk CVEs** for the `build-scan-push` path when building Online Boutique
`v0.10.5` from upstream Dockerfiles and retagging `redis:alpine`.

- Used only by `.github/workflows/build-scan-push.yml`
- Trivy still scans every image; listed CVEs do not fail the workflow
- **Regenerate** when `upstream_version` or `redis_tag` workflow inputs change
- **Review quarterly** — shrink the list as upstream publishes patched images

To regenerate after a version bump:

```bash
gh run view <run-id> --log-failed | rg -o 'CVE-[0-9]{4}-[0-9]+|GHSA-[a-z0-9-]+' | sort -u
```

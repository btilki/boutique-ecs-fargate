# Release

Release strategy for the boutique-ecs-fargate **reference** (single env `ref`, maturity **reference (torn down)** after proof). Not a multi-env CAB process.

## Versioning / tagging

| What | Scheme |
|------|--------|
| Git | Annotated tags `vMAJOR.MINOR.PATCH` on `main` when you cut a repo release (docs + Terraform + workflows). Optional `v0.y.z` while the reference evolves. |
| Container images | Immutable tag + **digest** in ECR; pins in `services/images.yaml`. Never treat `:latest` as source of truth. |
| ECS | Task definition **revision** per deploy; frontend may use native blue/green (bake) |

Traceability: git SHA → image tag/digest → task definition revision → (optional) Actions run URL.

## Environments

| Env | Role |
|-----|------|
| `ref` | Only environment in this repo (`terraform/envs/ref`). Rebuild via [`setup/`](setup/README.md); tear down via topic 14 when done. |

No staging/prod split — promote means “push scanned image → OIDC deploy into `ref`”.

## Pre-release gates

| Gate | Owner | Command / evidence |
|------|-------|--------------------|
| Cheap suite | Contributor | `make test` (`lint` + `docs-check` + `tf-validate`) |
| Policy | Contributor / CI | `make checkov` or Actions `ci-terraform` |
| Image scan | CI | `build-scan-push` — Trivy CRITICAL/HIGH (ignore file reviewed) |
| Security notes | Maintainer | [`../security.md`](../security.md) · [`../security-fc-review.md`](../security-fc-review.md) |
| Human approve | You | Explicit go for tag and/or live deploy |

Skip live storefront smoke while torn down; after rebuild, use setup topic 13 checklist.

## Promote path (tag → validate → promote → rollback)

```text
1. Tag (optional repo release)
   git tag -a vX.Y.Z -m "…" && git push origin vX.Y.Z

2. Validate
   make test && make checkov
   Actions: ci-terraform green on terraform changes

3. Build / scan / push
   Actions: build-scan-push → ECR digests
   Update services/images.yaml pins; commit

4. Promote (deploy)
   Actions: deploy (OIDC) — one service or service=all
   Frontend progressive path: setup topic 10

5. Validate live (when ref exists)
   HTTPS 200; cart/checkout; alarms OK on dashboard boutique-ecs-fargate-ref

6. Rollback if needed
   docs/runbooks/rollback-blue-green.md
   or redeploy previous digest (upgrade-images / deploy-rolling)
```

## Automated vs human-approved

| Automated | Human-approved |
|-----------|----------------|
| `ci-terraform` fmt/validate/Checkov on path filters | Cutting `vX.Y.Z` |
| Trivy in `build-scan-push` | First deploy after rebuild; `service=all` |
| Rolling update / BG controller once triggered | Destroy (`confirm=destroy-ref`) |
| CPU autoscaling in AWS | Raising max capacity / leaving `ref` up |

## Changelog / communication template

```markdown
## vX.Y.Z — YYYY-MM-DD

### Changed
- …

### Images
- service@sha256:… (from build-scan-push run <url>)

### Validation
- [ ] make test
- [ ] ci-terraform / Checkov
- [ ] deploy green (if ref live)
- [ ] smoke / topic 13 (if ref live)

### Rollback
- Previous tag: vX.Y.Z-1
- Previous frontend task definition: boutique-ecs-fargate-frontend:N
```

Paste into the GitHub Release body or a short PR description. No secrets.

## Rollback procedure

1. Prefer previous **task definition revision** — [rollback-blue-green](../runbooks/rollback-blue-green.md).
2. Or redeploy last known-good **digest** — [deploy-rolling](../runbooks/deploy-rolling.md).
3. Do not destroy to “fix” a bad revision unless ending the live window — [teardown](../runbooks/teardown.md).

## Related

- [deployment.md](deployment.md)
- [../runbooks/README.md](../runbooks/README.md)
- [../operations.md](../operations.md)
- Workflows: `.github/workflows/{ci-terraform,build-scan-push,deploy,destroy}.yml`

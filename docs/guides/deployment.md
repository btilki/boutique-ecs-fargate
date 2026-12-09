# Deployment

How images and task definitions reach the **ref** environment on ECS Fargate. This is **not** GitOps: CI deploys via OIDC ([ADR-0002](../adr/0002-ci-deploys-unlike-eks-gitops.md)).

Day-2 narrative: [operations](../operations.md).

## Paths

| Path | Workflow | What it does |
|------|----------|--------------|
| Build | `.github/workflows/build-scan-push.yml` | Build/retag → Trivy → push ECR digest / immutable tag |
| Deploy (rolling) | `.github/workflows/deploy.yml` | Register task definition revision → update service |
| Blue/green | deploy path + frontend controller | Native blue/green for frontend ([ADR-0004](../adr/0004-blue-green-native-vs-codedeploy.md)) |
| Destroy | `.github/workflows/destroy.yml` | Manual destroy of `ref` |

Image pins live under `services/` (for example `services/images.yaml`). See [pin matrix](../architecture.md#pin-matrix).

## Versioning

| What | Scheme |
|------|--------|
| Git | Optional annotated tags `vMAJOR.MINOR.PATCH` on `main` for a repo cut |
| Container images | Immutable tag + **digest** in ECR; pins in `services/images.yaml` — never `:latest` as truth |
| ECS | Task definition **revision** per deploy; frontend may use native blue/green |

Traceability: git SHA → image tag/digest → task definition revision → (optional) Actions run URL.

## Promote sequence

1. Land image or pin changes on the watched branch (or dispatch the workflows).
2. **Validate:** `make test` and `make checkov` (or Actions `ci-terraform`).
3. **Build-scan-push** produces an ECR digest / immutable tag; fail on CRITICAL/HIGH Trivy (documented ignores only).
4. Update pins in `services/images.yaml` (and tfvars image inputs when Terraform owns the task image).
5. **Deploy** assumes the OIDC deploy role, registers a new task definition revision, updates the ECS service.
6. **Frontend:** native blue/green shifts traffic across dual target groups; wait for bake / healthy targets.
7. Confirm Actions green, revision bump, and storefront HTTPS when `ref` is live.

**Do not:** Use static AWS keys in GitHub. Do not pin `:latest`. Do not leave paid edge resources after proof—run teardown (topic 14).

## Rollback

Prefer a previous task definition revision (or a known-good image pin + redeploy) over one-off Console edits.

| Situation | Start here |
|-----------|------------|
| Rolling / pin | [deploy-rolling](../runbooks/deploy-rolling.md) · [upgrade-images](../runbooks/upgrade-images.md) |
| Frontend blue/green | [rollback-blue-green](../runbooks/rollback-blue-green.md) |

## Rules

- OIDC only for AWS from Actions.
- Prefer digest or immutable `git-sha` tags.
- Rolling is default; blue/green is required for frontend proof (FR-05).
- Single env `ref` only — promote means push scanned image → OIDC deploy into `ref`.

## Related

- Rebuild order: [getting-started](getting-started.md) · [setup](setup/README.md)
- Architecture deploy flow: [architecture.md](../architecture.md)
- Proof: deploy revision shot **P05**, blue/green **P07** under `assets/images/`

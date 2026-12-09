# Deployment

How images and task definitions reach the **ref** environment on ECS Fargate. This is **not** GitOps: CI deploys via OIDC ([ADR-0002](../adr/0002-ci-deploys-unlike-eks-gitops.md)).

Release checklist (tag → validate → promote → rollback): [release.md](release.md).

## Paths

| Path | Workflow | What it does |
|------|----------|--------------|
| Build | `.github/workflows/build-scan-push.yml` | Build/retag → Trivy → push ECR digest / immutable tag |
| Deploy (rolling) | `.github/workflows/deploy.yml` | Register task definition revision → update service |
| Blue/green | deploy path + frontend controller | Native blue/green for frontend ([ADR-0004](../adr/0004-blue-green-native-vs-codedeploy.md)) |
| Destroy | `.github/workflows/destroy.yml` | Manual destroy of `ref` |

Image pins live under `services/` (for example `services/images.yaml`).

## Rules

- No static AWS keys in GitHub — OIDC only.
- Prefer digest or immutable `git-sha` tags; never `:latest` as the source of truth.
- Rolling is default; blue/green is required for frontend proof (FR-05).
- Rollback: previous task definition revision / [rollback-blue-green](../runbooks/rollback-blue-green.md).

## Related

- Rebuild order: [getting-started](getting-started.md) · [setup](setup/README.md)
- Day-2 deploy: [deploy-rolling](../runbooks/deploy-rolling.md) · [upgrade-images](../runbooks/upgrade-images.md)
- Architecture deploy flow: [architecture.md](../architecture.md)
- Proof: deploy revision shot **P05**, blue/green **P07**

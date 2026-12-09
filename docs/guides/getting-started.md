# Getting started

This page is the short path to **rebuild** the platform. After the reference run is torn down, you create AWS resources again. System map: [architecture](../architecture.md). Controls: [security](../security.md).

**Full steps:** follow [`docs/guides/setup/`](setup/README.md) topics **01 → 14**. Each topic explains any manual Console/GitHub/DNS steps in place. This page stays an overview.

Phase story (not a rebuild guide): [implementation plan](implementation-plan.md).

## Prerequisites

| Need | Notes |
|------|--------|
| AWS account | Default region: `eu-central-1` |
| CLI tools | Terraform ≥ 1.9, AWS CLI 2.x, Docker — versions in [setup 01](setup/01-prerequisites.md) |
| GitHub repo | Actions + OIDC to AWS (no long-lived keys) |
| Local checks | `make test` · `make checkov` when Checkov is installed — [`tests/README.md`](../../tests/README.md) |

## Bootstrap order

1. [01 Prerequisites](setup/01-prerequisites.md)
2. [02 Repo foundation](setup/02-repo-foundation.md)
3. [03 Remote state](setup/03-remote-state.md)
4. [04 Network / ECS / ECR / IAM](setup/04-network-ecs-ecr-iam.md)
5. [05 ALB / DNS / TLS](setup/05-alb-dns-tls.md)
6. [06 Secrets](setup/06-secrets.md)
7. [07 Boutique core services](setup/07-boutique-core-services.md)
8. [08 CI build-scan-push](setup/08-ci-build-scan-push.md)
9. [09 CI deploy](setup/09-ci-deploy.md)
10. [10 Blue/green](setup/10-blue-green.md)
11. [11 Observability](setup/11-observability.md)
12. [12 Hardening](setup/12-hardening.md)
13. [13 Readiness + proof](setup/13-readiness-proof.md)
14. [14 Teardown](setup/14-teardown.md)

Index: [setup/README.md](setup/README.md). Main contrast with EKS GitOps: [ADR-0002](../adr/0002-ci-deploys-unlike-eks-gitops.md).

## Verify (high level)

| Check | Where |
|-------|--------|
| Topic gates | Exit checks inside each setup topic |
| HTTPS storefront | Browser / `curl` to `https://boutique-ecs.biroltilki.art` |
| Service Connect | ECS console / AWS CLI service bindings |
| Deploy path | GitHub Actions deploy + new task definition revision |
| Pins | [pin matrix](../architecture.md#pin-matrix) · `services/images.yaml` |

Next: [deployment](deployment.md). Day-2: [operations](../operations.md).

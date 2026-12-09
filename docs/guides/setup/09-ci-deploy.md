# 09 — CI deploy

## Purpose

Deploy via GitHub Actions OIDC: register a new task definition revision and rolling-update the ECS service, then wait for stability.

## When to use

After [08 — CI build-scan-push](08-ci-build-scan-push.md). Before [10 — Blue/green](10-blue-green.md).

## Prerequisites

| Need | Notes |
|------|--------|
| Topics 07–08 | Services exist; ECR has scanned images |
| GitHub variable | `AWS_ROLE_GHA_DEPLOY_ARN` = Terraform `gha_deploy_role_arn` |
| jq | Provided on `ubuntu-latest` runners |

## Context

This is the intentional contrast with boutique-eks-gitops: **CI deploys** ([ADR-0002](../../adr/0002-ci-deploys-unlike-eks-gitops.md)). Rolling is the default; native blue/green is topic 10. CPU autoscaling (70% target, min 1 / max 2) is owned by the `ecs_service` Terraform module on every Boutique service — deploy workflows do not change those policies.

**Proof reminder — P05:** green deploy run **and** new task definition revision in ECS.

## Steps

### Step 1 — Set deploy role variable

| | |
|--|--|
| **Goal** | `AWS_ROLE_GHA_DEPLOY_ARN` configured |
| **Why** | OIDC assume for `deploy.yml` |
| **Commands** | See below |
| **Expected** | Variable set |
| **Validation** | Matches Terraform output |

```bash
terraform -chdir=terraform/envs/ref output -raw gha_deploy_role_arn
```

#### Manual — GitHub Actions variable (required)

1. Copy the deploy role ARN from the command above.
2. GitHub → repo → **Settings** → **Secrets and variables** → **Actions** → **Variables**.
3. **New repository variable** (or edit if present):
   - Name: `AWS_ROLE_GHA_DEPLOY_ARN`
   - Value: paste the ARN
4. Save. Keep push and deploy as **two separate** variables.

### Step 2 — Verify workflow file

| | |
|--|--|
| **Goal** | `deploy.yml` on default branch |
| **Why** | Actions needs committed YAML |
| **Commands** | See below |
| **Expected** | File exists |
| **Validation** | `workflow: OK` |

```bash
test -f .github/workflows/deploy.yml && echo "workflow: OK"
```

### Step 3 — Deploy one service (rolling)

| | |
|--|--|
| **Goal** | New revision + stable service |
| **Why** | FR-04 proof |
| **Commands** | Actions → deploy → Run workflow |
| **Expected** | Job green; revision increments |
| **Validation** | Capture **P05** |

#### Manual — run deploy (GUI)

1. Resolve an image URI (from topic 08 ECR digest), e.g.
   `<account>.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/frontend@sha256:…`
2. GitHub → **Actions** → **deploy** → **Run workflow**.
3. Inputs:
   - `service`: `frontend` (first proof)
   - `image_uri`: paste the full URI including `@sha256:…`
4. **Run workflow** → wait until green.
5. Console → **ECS** → cluster → service `boutique-ecs-fargate-frontend` → **Deployments** / **Task definitions** → confirm a **new revision** number.
6. Capture **P05** (Actions green + revision) → `assets/images/proof-05-deploy-revision.png`.

```bash
# After deploy:
aws ecs describe-task-definition \
  --task-definition boutique-ecs-fargate-frontend \
  --query 'taskDefinition.{rev:revision,image:containerDefinitions[0].image}' \
  --output table
```

### Step 4 — Optional deploy all

| | |
|--|--|
| **Goal** | Roll all core services to latest ECR images |
| **Why** | Sync `ref` after a full matrix push |
| **Commands** | workflow_dispatch with `service=all` |
| **Expected** | Matrix jobs stable |
| **Validation** | All services RUNNING |

### Step 5 — Topic 09 gate checklist

| | |
|--|--|
| **Goal** | PASS before blue/green |
| **Why** | Clear handoff |
| **Commands** | Checklist |
| **Expected** | All PASS |
| **Validation** | Continue only if PASS |

```bash
test -f .github/workflows/deploy.yml && echo "workflow: PASS" || echo "workflow: FAIL"
# After a successful run — revision should be > 1 once images changed:
aws ecs describe-services --cluster boutique-ecs-fargate-ref \
  --services boutique-ecs-fargate-frontend \
  --query 'services[0].{taskDef:taskDefinition,running:runningCount}' --output table
```

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| AssumeRole denied | Wrong branch/org in OIDC | Align tfvars + variable |
| `services-stable` timeout | Bad image / health checks | Check task stopped reason + ALB targets |
| PassRole denied | Deploy IAM stub too tight/loose | Expand/tighten topic 04 deploy policy (TODO topic 09) |
| Wrong container name | Matrix mismatch | Container names match boutique.tf (`frontend`, `cart`, …) |

## Fail modes

| If skipped | Later impact |
|------------|--------------|
| Only Terraform apply for images | Misses CI-deploy story vs EKS GitOps |
| No stability wait | Flaky “green” deploys |

## Security

- Deploy role is branch-pinned; do not widen `sub` to `*`.
- Prefer digest URIs (`@sha256:`) over moving tags.
- Destroy stays on a separate role/workflow (topic 14).

## Next step

When topic 09 checklist is **PASS**, go to [10 — Blue/green](10-blue-green.md).

---

### Topic 09 delivery record

| Path | Status |
|------|--------|
| `docs/guides/setup/09-ci-deploy.md` | created |
| `.github/workflows/deploy.yml` | created |

**Missing files for topic 09: NONE**
Live `ref`: OIDC deploy green; frontend task definition revision bumped; **P05** captured.
Note: `deploy.yml` `service=all` matrix covers all **11** Boutique services in `ref` (same short names as Terraform `boutique-ecs-fargate-<name>`).

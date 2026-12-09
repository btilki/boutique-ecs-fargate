# 10 — Blue/green

## Purpose

Prove progressive delivery on **frontend**: deployment circuit breaker with rollback, dual target groups for blue/green-style traffic shift, and a documented rollback path. CodeDeploy remains an ADR alternative only ([ADR-0004](../../adr/0004-blue-green-native-vs-codedeploy.md)).

## When to use

After [09 — CI deploy](09-ci-deploy.md). Before [11 — Observability](11-observability.md).

## Prerequisites

| Need | Notes |
|------|--------|
| Topics 07–09 | Frontend service + rolling deploy work |
| ALB module | Includes `frontend` + `frontend_green` target groups |
| Runbook | [`docs/runbooks/rollback-blue-green.md`](../../runbooks/rollback-blue-green.md) |

## Context

FR-05 requires native blue/green (or equivalent progressive proof) on frontend. Exact Console labels vary by AWS account/API version — capture what your account shows for **P07**.

**Proof reminder — P07:** blue/green or traffic-shift UI/events (or circuit-breaker rollback demo if native BG is unavailable).

## Steps

### Step 1 — Apply circuit breaker + green target group

| | |
|--|--|
| **Goal** | Terraform provides dual TGs + circuit breaker on services |
| **Why** | Safe rollback baseline |
| **Commands** | See below |
| **Expected** | Green TG ARN in outputs; services updated |
| **Validation** | Outputs non-empty |

```bash
cd terraform/envs/ref
terraform plan -input=false -out=tfplan
terraform apply -input=false tfplan
terraform output frontend_target_group_arn
terraform output frontend_green_target_group_arn
cd ../../..
```

### Step 2 — Capture current good revision

| | |
|--|--|
| **Goal** | Record known-good task definition revision |
| **Why** | Manual rollback target |
| **Commands** | See below |
| **Expected** | Revision number noted |
| **Validation** | `good: OK` |

```bash
aws ecs describe-task-definition --task-definition boutique-ecs-fargate-frontend \
  --query 'taskDefinition.revision' --output text
echo "good: OK — save this revision in your notes"
```

### Step 3 — Progressive delivery proof (pick A or B)

| | |
|--|--|
| **Goal** | Demonstrate controlled progressive change + recovery |
| **Why** | FR-05 / **P07** |
| **Commands** | A or B below |
| **Expected** | Screenshot evidence |
| **Validation** | Capture **P07** |

**Path A — ECS native blue/green (preferred for this reference)** — full Console path

1. Console → **Europe (Frankfurt)** → **ECS** → **Clusters** → `boutique-ecs-fargate-ref`.
2. Open service `boutique-ecs-fargate-frontend`.
3. **Update** / **Deploy** (button label varies) → look for deployment controller / strategy:
   - If **Blue/green** (or “ECS blue/green”) is offered, select it.
   - If only rolling is offered, stop Path A and use **Path B** (document the fallback in your notes).
4. When the UI asks for load balancer / target groups:
   - Primary (blue) = Terraform `frontend` target group
   - Alternate (green) = Terraform `frontend_green` target group
   Use ARNs from:

```bash
terraform -chdir=terraform/envs/ref output -raw frontend_target_group_arn
terraform -chdir=terraform/envs/ref output -raw frontend_green_target_group_arn
```

5. Start a deployment with a **new** image digest (via the Console wizard or by running `deploy.yml` after the service is configured for BG).
6. Watch **Deployments** / events for bake, traffic shift, or rollback.
7. Capture **P07** → `assets/images/proof-07-blue-green.png`.

**Path B — Circuit breaker rollback demo** (when native BG is unavailable)

1. Note the current good revision (Step 2).
2. Intentionally deploy a bad/nonexistent image via Actions **deploy** (or CLI) to frontend.
3. Console → ECS service → **Events** / **Deployments** → confirm failure and circuit-breaker rollback **or** follow [`rollback-blue-green.md`](../../runbooks/rollback-blue-green.md) to force the previous revision.
4. Capture **P07** showing failure + recovery (documented Path B proof).

```bash
# Path B recovery (if needed): see runbook — set GOOD_REV from Step 2
# GOOD_REV=<N>
```

### Step 4 — Verify storefront recovered

| | |
|--|--|
| **Goal** | HTTPS storefront healthy again |
| **Why** | Rollback actually worked |
| **Commands** | curl / browser |
| **Expected** | 200 from hostname |
| **Validation** | Targets healthy |

```bash
HOST=$(terraform -chdir=terraform/envs/ref output -raw hostname)
curl -sI "https://${HOST}/" | head -n 5
TG=$(terraform -chdir=terraform/envs/ref output -raw frontend_target_group_arn)
aws elbv2 describe-target-health --target-group-arn "$TG" --region eu-central-1
```

### Step 5 — Topic 10 gate checklist

| | |
|--|--|
| **Goal** | PASS before observability |
| **Why** | Clear handoff |
| **Commands** | Checklist |
| **Expected** | Runbook linked; P07 captured |
| **Validation** | Continue only if PASS |

```bash
test -f docs/runbooks/rollback-blue-green.md && echo "runbook: PASS" || echo "runbook: FAIL"
test -n "$(terraform -chdir=terraform/envs/ref output -raw frontend_green_target_group_arn 2>/dev/null)" && echo "green-tg: PASS" || echo "green-tg: FAIL"
```

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| No blue/green option in Console | Account/API preview / region | Use Path B + document; keep ADR-0004 CodeDeploy alternative for orgs that standardize on it |
| Green TG unused | BG not started | Expected until Path A run |
| Rollback loops | Persistently bad task | Pin last good revision; fix image |

## Fail modes

| If skipped | Later impact |
|------------|--------------|
| Only rolling forever | Misses FR-05 progressive-delivery proof |
| No runbook | Panic destroy instead of revision rollback |

## Security

- Do not widen deploy OIDC trust for “easier” experiments.
- Prefer digest deploys even during failure tests.

## Next step

When topic 10 checklist is **PASS**, go to [11 — Observability](11-observability.md).

---

### Topic 10 delivery record

| Path | Status |
|------|--------|
| `docs/guides/setup/10-blue-green.md` | created |
| `docs/runbooks/rollback-blue-green.md` | created |
| ALB green target group | added |
| ECS circuit breaker on services | added |

**Missing files for topic 10: NONE**
Live `ref`: native `BLUE_GREEN` on frontend (`:5`→`:6`, dual TGs); **P07** captured.
Terraform owns frontend `BLUE_GREEN` (bake 2), `load_balancer.advanced_configuration`, and `iam_ecs_infra_lb`. HTTPS production traffic uses the **default** listener rule with dual-TG weights matching live (`fe-g` = 100, `fe` = 0); ECS may shift weights on later deploys. Rebuild matches that live listener shape without a separate explicit `/*` rule.

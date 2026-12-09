# 06 — Secrets

## Purpose

Create Secrets Manager entries for the reference (starting with redis-cart password) and split ECS **execution** vs **task** IAM roles. Secret values stay in AWS — never in Git.

## When to use

After [05 — ALB, DNS, TLS](05-alb-dns-tls.md). Before [07 — Boutique core services](07-boutique-core-services.md).

## Prerequisites

| Need | Notes |
|------|--------|
| Topics 04–05 | Foundation + edge applied (or ready to re-apply with secrets module) |
| AWS auth | Same account / region `eu-central-1` |

## Context

Boutique cart uses Redis. Password injection uses task definition `secrets` (topic 07). Execution role pulls images/logs/secrets; task role is for app AWS APIs ([architecture — secrets flow](../../architecture.md)).

**Proof reminder — O03 (optional):** when roles exist, capture IAM/ECS showing distinct execution vs task roles → `proof-o03-task-roles.png`.

## Steps

### Step 1 — Confirm secrets module is wired

| | |
|--|--|
| **Goal** | Module and outputs present in `envs/ref` |
| **Why** | Topic 07 consumes ARNs |
| **Commands** | See below |
| **Expected** | Files exist |
| **Validation** | `module: OK` |

```bash
cd "$(git rev-parse --show-toplevel)"
test -f terraform/modules/secrets/main.tf
grep -q 'module "secrets"' terraform/envs/ref/main.tf && echo "module: OK"
```

### Step 2 — Plan and apply secrets

| | |
|--|--|
| **Goal** | Create secret + IAM roles |
| **Why** | Required before redis-cart / cart tasks |
| **Commands** | See below |
| **Expected** | Apply OK; ARNs in outputs |
| **Validation** | Secret described without printing value |

```bash
cd terraform/envs/ref
terraform init -input=false -backend-config=../../backend.hcl
terraform plan -input=false -out=tfplan
terraform apply -input=false tfplan
terraform output redis_secret_arn
terraform output ecs_execution_role_arn
terraform output ecs_task_role_arn
cd ../../..

SECRET_ARN=$(terraform -chdir=terraform/envs/ref output -raw redis_secret_arn)
aws secretsmanager describe-secret --secret-id "$SECRET_ARN" --region eu-central-1 \
  --query '{Name:Name,ARN:ARN}' --output table
```

Do **not** run `get-secret-value` in screenshots or commit the password.

#### Manual — Console verification (optional)

1. Console → **Secrets Manager** → secret named like `boutique-ecs-fargate/redis-cart` → confirm it exists; **do not** reveal the value in a screenshot.
2. **IAM** → **Roles** → open execution role and task role ARNs from `terraform output` → confirm they are **two different** roles.
3. Optional **O03**: crop showing both role names (redact account id if you prefer).

### Step 3 — Confirm role split

| | |
|--|--|
| **Goal** | Execution role ≠ task role |
| **Why** | Security NFR / least privilege |
| **Commands** | See below |
| **Expected** | Two different ARNs |
| **Validation** | `roles: OK` |

```bash
EXEC=$(terraform -chdir=terraform/envs/ref output -raw ecs_execution_role_arn)
TASK=$(terraform -chdir=terraform/envs/ref output -raw ecs_task_role_arn)
test "$EXEC" != "$TASK" && echo "roles: OK" || echo "roles: FAIL"
```

Optional: capture **O03**.

### Step 4 — Topic 06 gate checklist

| | |
|--|--|
| **Goal** | PASS before Boutique services |
| **Why** | Clear handoff |
| **Commands** | Checklist |
| **Expected** | All PASS |
| **Validation** | Continue only if PASS |

```bash
test -n "$(terraform -chdir=terraform/envs/ref output -raw redis_secret_arn 2>/dev/null)" && echo "secret: PASS" || echo "secret: FAIL"
test -n "$(terraform -chdir=terraform/envs/ref output -raw ecs_execution_role_arn 2>/dev/null)" && echo "execution: PASS" || echo "execution: FAIL"
test -n "$(terraform -chdir=terraform/envs/ref output -raw ecs_task_role_arn 2>/dev/null)" && echo "task: PASS" || echo "task: FAIL"
```

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `random` provider missing | Old init | `terraform init` after versions.tf update |
| Secret name conflict | Prior stack | Change prefix or delete old secret (recovery window 0 in this module) |
| Tempted to commit password | Process drift | Use outputs ARNs only; never paste values into docs |

## Fail modes

| If skipped | Later impact |
|------------|--------------|
| No secret ARN | redis-cart / cart cannot inject credentials safely |
| Single shared role | Breaks execution≠task discipline |

## Security

- Never commit secret strings, `terraform.tfstate` excerpts with values, or CI logs that print secrets.
- Prefer describing secrets by ARN in docs and task definitions.
- Rotate later via Secrets Manager + new task revision (not in this topic).

## Next step

When topic 06 checklist is **PASS**, go to [07 — Boutique core services](07-boutique-core-services.md).

---

### Delivery report (Phase B — topic 06)

| Path | Status |
|------|--------|
| `docs/guides/setup/06-secrets.md` | created |
| `terraform/modules/secrets/*` | created |
| `terraform/envs/ref` wired to `module.secrets` | updated |
| `versions.tf` random provider | updated |

**Missing files for topic 06: NONE**
**Apply** is Phase C — not run in this authoring step.

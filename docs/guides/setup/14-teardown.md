# 14 — Teardown

## Purpose

Destroy the `ref` stack in a fixed order, capture **P08**, and mark maturity **reference (torn down)**. Stop ALB / NAT / ECS / ECR billables. Docs and historical proof stay in Git.

## When to use

After [13 — Readiness + proof](13-readiness-proof.md) PASS, or early abort after any billable topic. Always follow the [teardown runbook](../../runbooks/teardown.md) order.

## Prerequisites

| Need | Notes |
|------|--------|
| AWS admin or destroy OIDC role | Local CLI **or** manual `destroy.yml` |
| `terraform/backend.hcl` + `envs/ref/terraform.tfvars` | Local destroy; GHA uses Secrets/Vars |
| Proof pack | Prefer P02–P07 done before destroy (P08 here) |

## Context

FR-08: manual destroy tears down the reference; README marks **reference (torn down)** after proof. No Kubernetes prune step — ECS services and ALB are Terraform-owned.

**Proof reminder — P08:** destroy success or empty cluster / gone ALB → `assets/images/proof-08-torn-down.png`. Mark Done in the checklist.

**Cost:** Goal is zero hourly ALB/NAT/Fargate charges for this stack.

## Steps

### Step 1 — Stop CI churn

| | |
|--|--|
| **Goal** | No deploy/build recreates load during destroy |
| **Why** | Race with teardown |
| **Commands** | Pause schedules; avoid pushing deploy triggers |
| **Expected** | No in-flight deploy workflows |
| **Validation** | Actions idle or cancelled |

#### Manual — stop CI churn

1. GitHub → repo → **Actions**.
2. Open any in-progress **deploy** / **build-scan-push** run → **Cancel workflow**.
3. Do not start new deploys until destroy finishes.

### Step 2 — Pre-destroy AWS check

| | |
|--|--|
| **Goal** | Know VPC / ALB / NAT / ECS before destroy |
| **Why** | Orphan audit baseline |
| **Commands** | See below |
| **Expected** | Inventory table / notes |
| **Validation** | `vpc_id` known |

```bash
cd "$(git rev-parse --show-toplevel)"
export AWS_REGION=eu-central-1
export AWS_DEFAULT_REGION=eu-central-1

VPC_ID=$(terraform -chdir=terraform/envs/ref output -raw vpc_id 2>/dev/null || true)
CLUSTER=$(terraform -chdir=terraform/envs/ref output -raw ecs_cluster_name 2>/dev/null || true)

echo "VPC=${VPC_ID} CLUSTER=${CLUSTER}"
aws ecs list-services --cluster "${CLUSTER:-none}" --region "$AWS_REGION" --output table 2>/dev/null || true
aws elbv2 describe-load-balancers --region "$AWS_REGION" \
  --query "LoadBalancers[?VpcId=='${VPC_ID}'].[LoadBalancerName,State.Code]" --output table 2>/dev/null || true
aws ec2 describe-nat-gateways --region "$AWS_REGION" \
  --filter Name=vpc-id,Values="${VPC_ID:-none}" \
  --query 'NatGateways[?State!=`deleted`].[NatGatewayId,State]' --output table 2>/dev/null || true
```

### Step 3 — Destroy foundation (local **or** GHA)

| | |
|--|--|
| **Goal** | `terraform destroy` for `envs/ref` succeeds |
| **Why** | Removes ECS, ALB, VPC, NAT, roles, alarms owned by state |
| **Commands** | Path A local (preferred for first rebuild) or Path B Actions |
| **Expected** | Exit 0; plan shows destroy of stack resources |
| **Validation** | Orphan audit in Step 4 |

**Path A — local (authoritative order in runbook):**

```bash
cd "$(git rev-parse --show-toplevel)/terraform/envs/ref"
test -f ../../backend.hcl
test -f terraform.tfvars
terraform init -backend-config=../../backend.hcl -reconfigure
terraform plan -destroy -out=destroy.tfplan
terraform apply destroy.tfplan
```

**Path B — GitHub Actions (manual setup + run)**

1. Get the destroy role ARN:

```bash
terraform -chdir=terraform/envs/ref output -raw gha_destroy_role_arn
```

2. GitHub → **Settings** → **Secrets and variables** → **Actions** → **Variables** → create `AWS_ROLE_GHA_DESTROY_ARN` = that ARN.
3. Same page → **Secrets** tab → create:
   - `TF_STATE_BUCKET` — same as local `backend.hcl` bucket
   - `TF_TFVARS` — **full contents** of your local `terraform/envs/ref/terraform.tfvars` (treat as secret)
4. **Actions** → **destroy** → **Run workflow**.
5. Input `confirm` must be exactly `destroy-ref` (typo → workflow refuses).
6. Wait for green. If it fails mid-way, use local Path A + [`docs/runbooks/teardown.md`](../../runbooks/teardown.md) (ENIs / TG deps).

```bash
# After GHA destroy, refresh local view:
aws ecs list-clusters --region eu-central-1 --output text
```

### Step 4 — Orphan audit

| | |
|--|--|
| **Goal** | No leftover ALB / NAT / ECS services / unexpected EIPs for this VPC |
| **Why** | Silent cost |
| **Commands** | See below |
| **Expected** | Empty or documented keepers (e.g. shared ACM you keep) |
| **Validation** | Notes in sign-off |

```bash
export AWS_REGION=eu-central-1
# Re-check with saved VPC_ID from Step 2; if VPC gone, filter by name prefix instead
aws elbv2 describe-load-balancers --region "$AWS_REGION" \
  --query "LoadBalancers[?contains(LoadBalancerName,'boutique-ecs')].[LoadBalancerName,State.Code]" --output table
aws ec2 describe-nat-gateways --region "$AWS_REGION" \
  --query 'NatGateways[?State==`available`].[NatGatewayId,VpcId,State]' --output table
aws ecs list-clusters --region "$AWS_REGION" --output text
aws ecr describe-repositories --region "$AWS_REGION" \
  --query "repositories[?contains(repositoryName,'boutique-ecs')].repositoryName" --output text || true
```

**ECR:** empty or delete repos if Terraform did not remove them (module should). **Remote state bucket + lock table:** destroy **last** and only if you do not plan an immediate rebuild — see runbook §4.

### Step 5 — Capture P08 and mark README torn down

| | |
|--|--|
| **Goal** | Proof + maturity badge |
| **Why** | Closed-reference honesty |
| **Commands** | Screenshot + edit README |
| **Expected** | P08 Done; badge **reference (torn down)** |
| **Validation** | Checklist + README |

#### Manual — P08 + README

1. Console crops that show empty/missing cluster or destroy success (ECS clusters list without `boutique-ecs-fargate-ref`, or green **destroy** Actions run) → `assets/images/proof-08-torn-down.png`.
2. Mark **P08** Done in [`docs/proof-screenshots-checklist.md`](../../proof-screenshots-checklist.md).
3. Edit `README.md` maturity badge to **reference (torn down)** (shields label like `reference%20(torn%20down)`) and note proofs are historical.

```bash
test -f assets/images/proof-08-torn-down.png && echo "P08 file: OK" || echo "P08: capture now"
grep -n 'maturity\|torn down\|Proof' README.md | head
```

### Step 6 — Topic 14 sign-off

| | |
|--|--|
| **Goal** | M6 clean teardown recorded |
| **Why** | Closes FR-08 |
| **Commands** | Fill table |
| **Expected** | PASS |
| **Validation** | No open Must leftovers |

| Field | Value |
|-------|--------|
| Milestone | M6 — Clean teardown |
| Destroy path | ☑ local · ☐ GHA destroy.yml |
| Orphan audit | ☑ clean (ECR force-deleted after non-empty repo block; ALB/NAT/ECS/VPC gone) |
| P08 | ☑ Done — `assets/images/proof-08-torn-down.png` |
| README maturity | ☑ **reference (torn down)** |
| Result | ☑ PASS |
| Signed by / UTC | 2026-12-09 — operator + agent |

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| Destroy stuck on ENI / SG | ALB or ENI still attached | Wait; delete leftover ALB/TG; retry |
| GHA confirm fails | Typo in `confirm` | Must be exactly `destroy-ref` |
| State lock | Interrupted apply | `terraform force-unlock` only if sure |
| ECR remains | Not in state / retention | Delete empty repos manually if desired |
| ACM left | You kept hostname cert | Document as intentional |

## Fail modes

| If skipped | Later impact |
|------------|--------------|
| No destroy | Ongoing ALB/NAT/Fargate cost |
| State bucket deleted first | Orphan resources with no TF recovery path |
| Badge still “reference” live | Misleading maturity |

## Security

- Destroy role is **broad by design** for full-stack `terraform destroy`; use only manual dispatch / local admin ([security.md](../../security.md)).
- Never commit `backend.hcl`, `terraform.tfvars`, or state.
- Cancel destroy mid-run only if you understand partial state.

## Next step

After topic 14 **PASS** / **Approved**: maturity is **reference (torn down)**. To rebuild later, start at [01 — Prerequisites](01-prerequisites.md). Day-2 ops (if you bring `ref` back): [`../../operations.md`](../../operations.md) · [`../../runbooks/`](../../runbooks/README.md). Release: [`../release.md`](../release.md).

---

### Delivery report (Phase B — topic 14)

| Path | Status |
|------|--------|
| `docs/guides/setup/14-teardown.md` | created |
| `docs/runbooks/teardown.md` | created |
| `.github/workflows/destroy.yml` | created |
| `terraform/modules/iam_github_oidc` destroy policy | scoped service list + docs |
| `docs/security.md` | destroy claim updated |
| README maturity / P08 | instructions in guide (apply after live destroy) |

**Missing authored files for topic 14: NONE**
Live destroy (local Path A) completed 2026-12-09: stack removed; ECR needed `--force` (module now sets `force_delete = true`). **P08** captured (empty ECS clusters, `eu-central-1`). Topic 14 **PASS**.

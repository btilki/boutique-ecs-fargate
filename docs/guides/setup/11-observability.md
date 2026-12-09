# 11 — Observability

## Purpose

Add CloudWatch-first observability: confirm Container Insights, create 3–5 metric alarms, and a simple dashboard. Optional alarm test for proof.

## When to use

After [10 — Blue/green](10-blue-green.md). Before [12 — Hardening](12-hardening.md).

## Prerequisites

| Need | Notes |
|------|--------|
| Topics 05–07 | ALB + frontend service generating metrics |
| Region | `eu-central-1` |

## Context

FR-07: logs (already per service), Container Insights, alarms. Deep SRE stays in boutique-gke-sre; this repo stays CloudWatch-native ([architecture](../../architecture.md)).

**Proof reminder — O01 (optional):** force an alarm to **ALARM** then recover → `proof-o01-alarm-test.png`.

## Steps

### Step 1 — Confirm log groups and Insights

| | |
|--|--|
| **Goal** | Logs exist; Insights enabled on cluster |
| **Why** | Baseline before alarms |
| **Commands** | See below |
| **Expected** | Log groups under `/ecs/boutique-ecs-fargate/` |
| **Validation** | `logs: OK` |

```bash
CLUSTER=$(terraform -chdir=terraform/envs/ref output -raw ecs_cluster_name)
aws ecs describe-clusters --clusters "$CLUSTER" --include SETTINGS \
  --query 'clusters[0].settings' --output table

aws logs describe-log-groups --region eu-central-1 \
  --log-group-name-prefix "/ecs/boutique-ecs-fargate" \
  --query 'logGroups[].logGroupName' --output table
echo "logs: OK"
```

### Step 2 — Apply observability module

| | |
|--|--|
| **Goal** | Create alarms + dashboard |
| **Why** | FR-07 metric alarms |
| **Commands** | See below |
| **Expected** | Five alarms + dashboard name |
| **Validation** | Outputs list alarms |

```bash
cd terraform/envs/ref
terraform plan -input=false -out=tfplan
terraform apply -input=false tfplan
terraform output cloudwatch_alarm_names
terraform output cloudwatch_dashboard_name
cd ../../..
```

### Step 3 — Open dashboard

| | |
|--|--|
| **Goal** | Open the CloudWatch dashboard |
| **Why** | Day-2 operations view |
| **Commands** | Console |
| **Expected** | Widgets show ALB + frontend metrics |
| **Validation** | Screenshot optional |

#### Manual — open the dashboard (no create)

Terraform already created the dashboard. You only open and read it.

1. Console → **CloudWatch** → region **Europe (Frankfurt)**.
2. Left sidebar → **Dashboards** → **Dashboards list**.
3. Click `boutique-ecs-fargate-ref` (or the name from `terraform output cloudwatch_dashboard_name`).
4. If widgets show no data: open `https://<hostname>/` several times → wait 1–2 minutes → refresh the dashboard.
5. You do **not** need to add widgets, SNS topics, or anomaly detection for this reference.

### Step 4 — Optional alarm test (O01)

| | |
|--|--|
| **Goal** | Prove alarm transitions |
| **Why** | Optional proof |
| **Commands** | See below |
| **Expected** | ALARM then OK |
| **Validation** | Capture **O01** |

#### Manual — alarm test (pick one short method)

**Method A — temporary threshold (Console setting you change)**

1. CloudWatch → **Alarms** → **All alarms**.
2. Search box: `boutique-ecs-fargate`.
3. Open e.g. `boutique-ecs-fargate-alb-unhealthy-hosts` (exact prefix may match `name_prefix`).
4. Note **Threshold** and **Datapoints** (write them down).
5. **Edit** → Conditions → set Threshold to a value that will breach during your test (or keep threshold and use Method B to create unhealthy hosts).
6. Notification: leave **no SNS** / remove actions if prompted — paging is out of scope.
7. **Update alarm** → wait until state **In alarm** → screenshot.
8. **Edit** again → restore the original threshold → **Update alarm** → wait **OK**.
9. Save crop(s) as `assets/images/proof-o01-alarm-test.png`.

**Method B — brief desired-count dip (CLI)**

```bash
CLUSTER=$(terraform -chdir=terraform/envs/ref output -raw ecs_cluster_name)
SVC=$(terraform -chdir=terraform/envs/ref output -raw frontend_service_name)
aws ecs update-service --cluster "$CLUSTER" --service "$SVC" --desired-count 0 --region eu-central-1
# Wait until UnHealthyHostCount / alarm shows ALARM — capture O01
aws ecs update-service --cluster "$CLUSTER" --service "$SVC" --desired-count 1 --region eu-central-1
# Wait for OK / healthy targets
```

Prefer a short, controlled test. Restore desired count immediately.

### Step 5 — Topic 11 gate checklist

| | |
|--|--|
| **Goal** | PASS before hardening |
| **Why** | Clear handoff |
| **Commands** | Checklist |
| **Expected** | All PASS |
| **Validation** | Continue only if PASS |

```bash
test -n "$(terraform -chdir=terraform/envs/ref output -raw cloudwatch_dashboard_name 2>/dev/null)" && echo "dashboard: PASS" || echo "dashboard: FAIL"
aws cloudwatch describe-alarms --alarm-name-prefix boutique-ecs-fargate --region eu-central-1 \
  --query 'length(MetricAlarms)' --output text
```

Expect at least `5` alarms.

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| No ALB metrics | No traffic yet | Hit the storefront a few times |
| ECS CPU missing | Wrong service name dimension | Confirm `frontend_service_name` output |
| Alarm insufficient data | New stack | Generate traffic; wait one period |

## Fail modes

| If skipped | Later impact |
|------------|--------------|
| No alarms | Cannot show operability / O01 |
| Infinite / never-applied retention | Cost creep or Checkov drift — code sets **365d** (not 7d): post-teardown debugging needs weeks of history; CMK skipped. Live may still show 7 until that update is applied. |

## Security

- Dashboards are account-local; do not paste account IDs into public docs carelessly.
- Alarm actions (SNS/PagerDuty) are out of scope for this reference unless you add them later.

## Next step

When topic 11 checklist is **PASS**, go to [12 — Hardening](12-hardening.md).

---

### Topic 11 delivery record

| Path | Status |
|------|--------|
| `docs/guides/setup/11-observability.md` | created |
| `terraform/modules/observability/*` | created |
| `terraform/envs/ref/observability.tf` | created |
| ALB ARN suffix outputs | added |

**Missing files for topic 11: NONE**
Live `ref`: five alarms + dashboard `boutique-ecs-fargate-ref`; **O01** ALARM→OK captured.
Five alarms match live; `alarm_actions` / `ok_actions` stay empty (no SNS). Unhealthy-host alarm stays on the primary (`fe`) TG only.

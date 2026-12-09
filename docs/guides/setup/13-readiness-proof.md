# 13 — Readiness + proof

## Purpose

Close the live reference window with an evidence pack: walk a readiness checklist (Must rows), fill core proof shots **P02–P07** (plus easy optionals), and wire the README **Proof** section like the Boutique siblings. Teardown is **topic 14** — start it the same day after PASS.

## When to use

After [12 — Hardening](12-hardening.md). Before [14 — Teardown](14-teardown.md).

## Prerequisites

| Need | Notes |
|------|--------|
| Topics 03–12 | Applied far enough that HTTPS, services, CI, blue/green, and alarms exist |
| Checklist | [`docs/proof-screenshots-checklist.md`](../../proof-screenshots-checklist.md) |
| Capture tools | Browser + AWS Console + GitHub Actions UI (or CLI evidence notes) |

## Context

FR-01…07 need proof, not only Terraform. This topic does **not** add billable resources. The stack still costs until topic 14 destroys it.

**README pick (prefer):** P01, P02, P03, P05, P07, plus P04 or P08.
**P08** is captured in topic 14 after destroy — do not block topic 13 PASS on P08.

**Cost:** Finish proofs and go to teardown the same session when possible.

## Readiness checklist (sections A–E)

Tick a **Must** row only when you have a short evidence note (URL, redacted screenshot path, or command snippet). **Should** rows do not block PASS.

### Section A — Foundation (topics 03–04)

| ID | Req | Check | Evidence | Done |
|----|-----|-------|----------|------|
| A1 | Must | Remote state in use for `envs/ref` (S3 + `use_lockfile`; not local-only) | backend bucket name (redact account) | ☐ |
| A2 | Must | VPC + ECS cluster exist in `eu-central-1` | Console crop or `aws ecs describe-clusters` | ☐ |
| A3 | Must | ECR repos present; scan-on-push enabled | ECR Console or `aws ecr describe-repositories` | ☐ |
| A4 | Must | GitHub OIDC roles for push + deploy (no long-lived AWS keys in Actions) | IAM role ARNs / trust for `token.actions.githubusercontent.com` | ☐ |

### Section B — Edge, TLS, secrets (topics 05–06)

| ID | Req | Check | Evidence | Done |
|----|-----|-------|----------|------|
| B1 | Must | ALB HTTPS listener + ACM **Issued** | Console or `aws acm list-certificates` | ☐ |
| B2 | Must | Public `https://…` returns 200 (or 302) on storefront | `curl -I` + **P02** | ☐ |
| B3 | Must | Secrets via Secrets Manager / SSM; no secrets in Git | secret ARN / task secret refs | ☐ |
| B4 | Should | Distinct task **execution** vs **task** roles | **O03** | ☐ |

### Section C — Boutique + Service Connect (topic 07)

| ID | Req | Check | Evidence | Done |
|----|-----|-------|----------|------|
| C1 | Must | Core services running (frontend, productcatalog, cart, checkout, redis-cart) | ECS services list | ☐ |
| C2 | Must | Service Connect / Cloud Map binding visible | **P03** | ☐ |
| C3 | Must | Happy path works (add-to-cart or checkout) | **P04** (or honest note if MVP scope limits checkout) | ☐ |
| C4 | Should | Image pins digest / immutable tags in `services/images.yaml` | file snippet | ☐ |

### Section D — CI delivery (topics 08–09)

| ID | Req | Check | Evidence | Done |
|----|-----|-------|----------|------|
| D1 | Must | Build-scan-push green (Trivy) with image in ECR | Actions URL + **P06** | ☐ |
| D2 | Must | OIDC deploy green + new task definition revision | Actions URL + **P05** | ☐ |
| D3 | Should | Checkov / Trivy gate visible in CI | **O02** | ☐ |

### Section E — Progressive delivery + ops (topics 10–12)

| ID | Req | Check | Evidence | Done |
|----|-----|-------|----------|------|
| E1 | Must | Frontend blue/green or traffic-shift / circuit-breaker rollback proven | **P07** + [rollback runbook](../../runbooks/rollback-blue-green.md) | ☐ |
| E2 | Must | CloudWatch alarms + dashboard present | alarm count / dashboard name | ☐ |
| E3 | Should | Alarm test ALARM → OK | **O01** | ☐ |
| E4 | Must | Hardening review done (Checkov config, SG/IAM, retention) | topic 12 checklist PASS | ☐ |
| E5 | Must | README **Proof** section lists picks with image paths | `README.md` § Proof | ☐ |

### Sign-off

| Field | Value |
|-------|--------|
| Milestone | M5 — Operable reference (proof pack) |
| Must rows open | _(must be 0 for PASS)_ |
| Result | ☐ PASS · ☐ FAIL |
| Signed by | |
| UTC date | |
| Teardown | ☐ Topic 14 started same session · ☐ Scheduled: ___ |
| Notes | _(open Should / optional gaps)_ |

---

## Steps

### Step 1 — Walk readiness checklist A–E

| | |
|--|--|
| **Goal** | Every **Must** row has evidence |
| **Why** | Sign-off is evidence-based |
| **Commands** | See below |
| **Expected** | Gaps listed explicitly; Must gaps → 0 before PASS |
| **Validation** | Sign-off table ready to mark |

```bash
cd "$(git rev-parse --show-toplevel)"
test -f docs/guides/setup/13-readiness-proof.md
test -f docs/proof-screenshots-checklist.md

# Sample collectors (adjust names from terraform outputs)
REGION=eu-central-1
CLUSTER="$(terraform -chdir=terraform/envs/ref output -raw ecs_cluster_name 2>/dev/null || true)"
HOST="$(terraform -chdir=terraform/envs/ref output -raw storefront_hostname 2>/dev/null || true)"

aws ecs list-services --cluster "$CLUSTER" --region "$REGION" --output table || true
aws ecr describe-repositories --region "$REGION" --query 'repositories[].repositoryName' --output text || true
test -n "$HOST" && curl -sI "https://${HOST}" | head -n 5 || echo "Set HOST from ALB/DNS outputs"

aws cloudwatch describe-alarms --alarm-name-prefix boutique-ecs-fargate --region "$REGION" \
  --query 'length(MetricAlarms)' --output text || true
```

Open this file and the proof checklist. Tick only with evidence notes.

For **where to click** in AWS/GitHub when capturing evidence, use the per-topic **Manual** sections and the [Manual work vs Terraform](README.md#manual-work-vs-terraform-read-this-first) map in the setup index.

### Step 2 — Capture missing core proofs P02–P07

| | |
|--|--|
| **Goal** | Fill open core shots (except P08) |
| **Why** | README + closed-reference evidence |
| **Commands** | Console / browser / Actions — save under `assets/images/` |
| **Expected** | Checklist rows Done for P02–P07 (honest skip only if you document why) |
| **Validation** | Files exist for captured IDs |

| ID | What to open | Suggested file |
|----|--------------|----------------|
| P02 | Browser HTTPS storefront 200 | `assets/images/proof-02-https-storefront.png` |
| P03 | ECS services + Service Connect / Cloud Map | `assets/images/proof-03-ecs-service-connect.png` |
| P04 | Add-to-cart or checkout path | `assets/images/proof-04-checkout.png` |
| P05 | Green OIDC deploy + new task def revision | `assets/images/proof-05-deploy-revision.png` |
| P06 | ECR image digest / immutable tag | `assets/images/proof-06-ecr-digest.png` |
| P07 | Blue/green or traffic shift / rollback proof | `assets/images/proof-07-blue-green.png` |

Optional if easy: **O01–O04** → `proof-o0N-*.png` (see checklist). Prefer also copying setup-tied crops under `assets/images/setup/` when that helps the narrative.

```bash
# After captures (example checks — only assert files you actually took)
ls -la assets/images/architecture-overview.png
ls -la assets/images/proof-02-https-storefront.png 2>/dev/null || echo "P02 pending"
ls -la assets/images/proof-03-ecs-service-connect.png 2>/dev/null || echo "P03 pending"
ls -la assets/images/proof-05-deploy-revision.png 2>/dev/null || echo "P05 pending"
ls -la assets/images/proof-07-blue-green.png 2>/dev/null || echo "P07 pending"
```

Mark each Done row in [`docs/proof-screenshots-checklist.md`](../../proof-screenshots-checklist.md).

### Step 3 — Wire README Proof section

| | |
|--|--|
| **Goal** | Sibling-style Proof with 5–6 picks |
| **Why** | Readers see historical evidence after teardown |
| **Commands** | Edit `README.md` § Proof; embed captured PNGs |
| **Expected** | Captions + images for picks; note historical after destroy |
| **Validation** | `grep -n '## Proof' README.md` shows embeds |

Prefer embeds for **P01, P02, P03, P05, P07** (+ **P04** if captured). Leave a one-line note that remaining crops live under `assets/images/` and that the stack is short-lived / torn down after proof.

Template captions (English B2):

- **Architecture (P01)** — ALB → Fargate → Service Connect → ECR / Secrets / CloudWatch
- **HTTPS storefront (P02)** — public `https://…` 200
- **Service Connect (P03)** — core services running with discovery
- **OIDC deploy (P05)** — green Actions run + new task definition revision
- **Blue/green (P07)** — frontend progressive delivery proof
- **Checkout (P04)** — optional README pick if stronger than waiting for P08

Do not invent screenshots. If a pick is still missing, keep the caption and a clear “capture during live window” note — do not mark Must E5 until the README structure matches reality.

### Step 4 — Sign-off and hand off to teardown

| | |
|--|--|
| **Goal** | PASS with zero open Must rows; start topic 14 |
| **Why** | Stop spend; freeze evidence |
| **Commands** | Fill sign-off table; open topic 14 |
| **Expected** | Result = PASS; teardown started same day when possible |
| **Validation** | Checklist Must = 0 |

```bash
test -f docs/guides/setup/14-teardown.md || echo "Topic 14 guide may still be Phase B — author/approve before destroy commands"
grep -n 'Sign-off\|Result' docs/guides/setup/13-readiness-proof.md | head
```

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| HTTPS fails | ACM / DNS / SG | Revisit topic 05 |
| No Service Connect UI | Wrong cluster/service | Confirm outputs from topic 07 |
| Deploy green but no revision bump | Wrong service / skipped register | Re-run topic 09 path |
| P04 weak | MVP without full checkout | Document honest path; still capture cart if possible |
| README broken images | Paths wrong / files not committed | Fix paths; commit PNGs before teardown |

## Fail modes

| If skipped | Later impact |
|------------|--------------|
| No proof pack | Cannot claim closed reference with evidence |
| PASS with open Must | False readiness; rebuild pain |
| Stack left running after PASS | Cost + attack surface |

## Security

- Redact account IDs, emails, and tokens in screenshots.
- Do not paste secrets into the checklist Evidence column.
- Prefer OIDC proof over any static key story.

## Next step

When sign-off is **PASS**, go to [14 — Teardown](14-teardown.md) the same day when possible. Capture **P08** there.

---

### Delivery report (Phase B — topic 13)

| Path | Status |
|------|--------|
| `docs/guides/setup/13-readiness-proof.md` | created |
| `README.md` § Proof | wired for picks (P01 embedded; live shots filled in Phase C) |
| `docs/operations.md` | rollback runbook link corrected |
| `assets/images/` proof PNGs P02–P07 | **Phase C live captures** (TODO steps 2–3) — P01 already present |

**Missing authored files for topic 13: NONE**
**Live screenshot capture / apply** is Phase C — not executed in this authoring step.

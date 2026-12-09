# 13 — Readiness + proof

## Purpose

Close the live reference window with evidence: walk a readiness checklist (Must rows), fill core proof shots **P02–P07** (plus optional shots when available), and wire the README **Proof** section like the Boutique siblings. Teardown is **topic 14** — start it the same day after PASS.

## When to use

After [12 — Hardening](12-hardening.md). Before [14 — Teardown](14-teardown.md).

## Prerequisites

| Need | Notes |
|------|--------|
| Topics 03–12 | Applied far enough that HTTPS, services, CI, blue/green, and alarms exist |
| Capture list | Shot table in this topic (P01–P08 + O01–O04) |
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
| A1 | Must | Remote state in use for `envs/ref` (S3 + `use_lockfile`; not local-only) | S3 bucket `boutique-ecs-fargate-tfstate-*` (`use_lockfile`) | ✅ |
| A2 | Must | VPC + ECS cluster exist in `eu-central-1` | Cluster `boutique-ecs-fargate-ref` ACTIVE; 11 running tasks | ✅ |
| A3 | Must | ECR repos present; scan-on-push enabled | `frontend` IMMUTABLE + `scanOnPush=true`; **P06** | ✅ |
| A4 | Must | GitHub OIDC roles for push + deploy (no long-lived AWS keys in Actions) | `…-gha-ecr-push` / `…-gha-ecs-deploy`; immutable `sub` on `main` | ✅ |

### Section B — Edge, TLS, secrets (topics 05–06)

| ID | Req | Check | Evidence | Done |
|----|-----|-------|----------|------|
| B1 | Must | ALB HTTPS listener + ACM **Issued** | **O04**; HTTPS listener on ALB | ✅ |
| B2 | Must | Public `https://…` returns 200 (or 302) on storefront | `curl -sI https://boutique-ecs.biroltilki.art/` → HTTP/2 200; **P02** | ✅ |
| B3 | Must | Secrets via Secrets Manager / SSM; no secrets in Git | `…/redis-cart/password` Secrets Manager ARN; `/secrets/` gitignored | ✅ |
| B4 | Should | Distinct task **execution** vs **task** roles | **O03** | ✅ |

### Section C — Boutique + Service Connect (topic 07)

| ID | Req | Check | Evidence | Done |
|----|-----|-------|----------|------|
| C1 | Must | Core services running (frontend, productcatalog, cart, checkout, redis-cart) | All 11 ECS services desired=1; core path healthy | ✅ |
| C2 | Must | Service Connect / Cloud Map binding visible | **P03** | ✅ |
| C3 | Must | Happy path works (add-to-cart or checkout) | **P04** | ✅ |
| C4 | Should | Image pins digest / immutable tags in `services/images.yaml` | Digests under `services/images.yaml`; ECR IMMUTABLE | ✅ |

### Section D — CI delivery (topics 08–09)

| ID | Req | Check | Evidence | Done |
|----|-----|-------|----------|------|
| D1 | Must | Build-scan-push green (Trivy) with image in ECR | [build-scan-push #5](https://github.com/btilki/boutique-ecs-fargate/actions/runs/48348848568) + **P06** | ✅ |
| D2 | Must | OIDC deploy green + new task definition revision | [deploy #1](https://github.com/btilki/boutique-ecs-fargate/actions/runs/48352861618) → frontend `:5`; **P05** | ✅ |
| D3 | Should | Checkov / Trivy gate visible in CI | **O02**; ci-terraform green | ✅ |

### Section E — Progressive delivery + ops (topics 10–12)

| ID | Req | Check | Evidence | Done |
|----|-----|-------|----------|------|
| E1 | Must | Frontend blue/green or traffic-shift / circuit-breaker rollback proven | Native `BLUE_GREEN` `:5`→`:6`; **P07** + [rollback runbook](../../runbooks/rollback-blue-green.md) | ✅ |
| E2 | Must | CloudWatch alarms + dashboard present | 5 alarms; dashboard `boutique-ecs-fargate-ref` | ✅ |
| E3 | Should | Alarm test ALARM → OK | **O01** | ✅ |
| E4 | Must | Hardening review done (Checkov config, SG/IAM, retention) | Topic 12 PASS; `docs/security.md` refreshed | ✅ |
| E5 | Must | README **Proof** section lists picks with image paths | `README.md` § Proof embeds P01–P05, P07 + P04 | ✅ |

### Sign-off

| Field | Value |
|-------|--------|
| Milestone | M5 — Operable reference (proof set) |
| Must rows open | **0** |
| Result | ✅ PASS |
| Signed by | Operator + agent (2026-12-09 session) |
| UTC date | 2026-12-09 |
| Teardown | ☐ Topic 14 started same session · ☐ Scheduled: ___ |
| Notes | P08 open until topic 14. Should rows all Done. Stack still billable until destroy. |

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
test -d assets/images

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

Open this file. Tick readiness rows only with evidence notes.

For **where to click** in AWS/GitHub when capturing evidence, use the per-topic **Manual** sections and the [Manual work vs Terraform](README.md#manual-work-vs-terraform-read-this-first) map in the setup index.

### Step 2 — Capture missing core proofs P02–P07

| | |
|--|--|
| **Goal** | Fill open core shots (except P08) |
| **Why** | README + closed-reference evidence |
| **Commands** | Console / browser / Actions — save under `assets/images/` |
| **Expected** | Files under `assets/images/` for P02–P07 (skip only when you document why) |
| **Validation** | Files exist for captured IDs |

| ID | What to open | Suggested file |
|----|--------------|----------------|
| P02 | Browser HTTPS storefront 200 | `assets/images/proof-02-https-storefront.png` |
| P03 | ECS services + Service Connect / Cloud Map | `assets/images/proof-03-ecs-service-connect.png` |
| P04 | Add-to-cart or checkout path | `assets/images/proof-04-checkout.png` |
| P05 | Green OIDC deploy + new task def revision | `assets/images/proof-05-deploy-revision.png` |
| P06 | ECR image digest / immutable tag | `assets/images/proof-06-ecr-digest.png` |
| P07 | Blue/green or traffic shift / rollback proof | `assets/images/proof-07-blue-green.png` |

Optional if easy: **O01–O04** → `proof-o0N-*.png`. Prefer also copying setup-tied crops under `assets/images/setup/` when that helps the narrative.

| ID | Capture | Suggested file |
|----|---------|----------------|
| O01 | CloudWatch alarm test (ALARM → OK) | `proof-o01-alarm-test.png` |
| O02 | Trivy / Checkov green in Actions | `proof-o02-scan-gate.png` |
| O03 | Distinct task execution role vs task role | `proof-o03-task-roles.png` |
| O04 | ACM certificate Issued | `proof-o04-acm-issued.png` |
| P01 | Architecture diagram | `architecture-overview.png` |
| P08 | Destroy / empty cluster (topic 14) | `proof-08-torn-down.png` |

```bash
# After captures (example checks — only assert files you actually took)
ls -la assets/images/architecture-overview.png
ls -la assets/images/proof-02-https-storefront.png 2>/dev/null || echo "P02 pending"
ls -la assets/images/proof-03-ecs-service-connect.png 2>/dev/null || echo "P03 pending"
ls -la assets/images/proof-05-deploy-revision.png 2>/dev/null || echo "P05 pending"
ls -la assets/images/proof-07-blue-green.png 2>/dev/null || echo "P07 pending"
```

Confirm each captured file exists under `assets/images/` (or say “captured” in the session notes).

### Step 3 — Wire README Proof section

| | |
|--|--|
| **Goal** | Sibling-style Proof with 5–6 picks |
| **Why** | Readers see historical evidence after teardown |
| **Commands** | Edit `README.md` § Proof; embed captured PNGs |
| **Expected** | Captions + images for picks; note historical after destroy |
| **Validation** | `grep -n '## Proof' README.md` shows embeds |

Prefer embeds for **P01, P02, P03, P05, P07** (+ **P04** if captured). Leave a one-line note that remaining crops live under `assets/images/` and that the stack is short-lived / torn down after proof.

Suggested captions:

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
test -f docs/guides/setup/14-teardown.md || echo "Topic 14 guide missing — author or approve it before destroy commands"
grep -n 'Sign-off\|Result' docs/guides/setup/13-readiness-proof.md | head
```

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| HTTPS fails | ACM / DNS / SG | Revisit topic 05 |
| No Service Connect UI | Wrong cluster/service | Confirm outputs from topic 07 |
| Deploy green but no revision bump | Wrong service / skipped register | Re-run topic 09 path |
| P04 weak | MVP without full checkout | Document the limited path; still capture cart if possible |
| README broken images | Paths wrong / files not committed | Fix paths; commit PNGs before teardown |

## Fail modes

| If skipped | Later impact |
|------------|--------------|
| No proof set | Cannot claim closed reference with evidence |
| PASS with open Must | False readiness; rebuild pain |
| Stack left running after PASS | Cost + attack surface |

## Security

- Redact account IDs, emails, and tokens in screenshots.
- Do not paste secrets into the checklist Evidence column.
- Prefer OIDC proof over any static key story.

## Next step

When sign-off is **PASS**, go to [14 — Teardown](14-teardown.md) the same day when possible. Capture **P08** there.

---

### Topic 13 delivery record

| Path | Status |
|------|--------|
| `docs/guides/setup/13-readiness-proof.md` | created |
| `README.md` § Proof | wired for picks (P01–P07 + P04 embedded where chosen) |
| `docs/operations.md` | rollback runbook link corrected |
| `assets/images/` proof PNGs P02–P07 | ✅ captured (P08 at topic 14) |

**Missing authored files for topic 13: NONE**
Readiness sign-off: **PASS (2026-12-09).**

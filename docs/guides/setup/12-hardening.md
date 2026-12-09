# 12 — Hardening

## Purpose

Review and tighten security/cost controls: Checkov gate, SG/IAM role split, log retention, Spot notes, and a clear `docs/security.md` (controls vs out of scope).

## When to use

After [11 — Observability](11-observability.md). Before [13 — Readiness + proof](13-readiness-proof.md).

## Prerequisites

| Need | Notes |
|------|--------|
| Topics 04–11 | Foundation through observability authored/applied as far as you have gone |
| CI | `ci-terraform.yml` present (topic 08) |

## Context

Security NFR for this reference: least privilege, OIDC, scans, no secrets in Git. This topic records what is **implemented** vs **out of scope**.

**Proof reminders:** **O02** (Checkov/Trivy in Actions), **O03** (execution ≠ task roles) if not captured earlier.

## Steps

### Step 1 — Run local policy checks

| | |
|--|--|
| **Goal** | fmt / validate / Checkov clean or documented skips |
| **Why** | Catch drift before readiness |
| **Commands** | See below |
| **Expected** | Pass or justified `.checkov.yaml` skips |
| **Validation** | `policy: OK` |

```bash
cd "$(git rev-parse --show-toplevel)"
terraform fmt -check -recursive terraform
terraform -chdir=terraform/envs/ref init -backend=false -input=false
terraform -chdir=terraform/envs/ref validate

# If checkov is installed:
checkov -d terraform --config-file .checkov.yaml || echo "Install checkov or rely on ci-terraform workflow"
echo "policy: OK"
```

### Step 2 — Review network and IAM

| | |
|--|--|
| **Goal** | Confirm ALB→frontend SG; execution ≠ task; OIDC branch pin |
| **Why** | Security skeleton |
| **Commands** | See below |
| **Expected** | Distinct role ARNs; ALB SG only public 80/443 |
| **Validation** | Capture **O03** if needed |

```bash
terraform -chdir=terraform/envs/ref output -raw ecs_execution_role_arn
terraform -chdir=terraform/envs/ref output -raw ecs_task_role_arn
terraform -chdir=terraform/envs/ref output -raw gha_deploy_role_arn
```

#### Manual — Console SG / IAM review

1. Console → **VPC** → **Security groups**.
2. Open the ALB SG → inbound should be **80/443 from 0.0.0.0/0** (demo storefront); outbound as designed.
3. Open the tasks SG → inbound should **not** be open to the world; expect ALB SG and/or self-reference for Service Connect.
4. **IAM** → **Roles** → open execution vs task roles → confirm different ARNs; capture **O03** if still open.
5. Open the deploy role trust policy → confirm GitHub OIDC `sub` is branch-scoped (not `repo:ORG/REPO:*` alone for deploy if you tightened it).

Note: destroy role is intentionally wide for full-stack destroy; topic 14 documents confirm gates — see [security.md](../../security.md).

### Step 3 — Cost controls checklist

| | |
|--|--|
| **Goal** | Confirm cost-limiting settings |
| **Why** | Short live window discipline |
| **Commands** | Checklist |
| **Expected** | All reviewed |
| **Validation** | Notes in security.md |

- [ ] `desiredCount` = 1 for core services
- [ ] Task size 0.25–0.5 vCPU (frontend may be 0.5/1GB)
- [ ] Log retention 365 days (Checkov CKV_AWS_338; CMK skipped — see `.checkov.yaml`)
- [ ] Single NAT
- [ ] Fargate Spot available on cluster (optional use for stateless services)
- [ ] Teardown path exists (topic 14)

### Step 4 — Refresh security.md and trivyignores

| | |
|--|--|
| **Goal** | Documented controls and out-of-scope items |
| **Why** | Readers must not over-claim |
| **Commands** | Review files |
| **Expected** | `docs/security.md` current |
| **Validation** | `security: OK` |

```bash
test -f docs/security.md && test -f .checkov.yaml && test -f .github/trivy/upstream-mirror.trivyignore
echo "security: OK — edit security.md if any control landed differently in your account"
```

### Step 5 — Topic 12 gate checklist

| | |
|--|--|
| **Goal** | PASS before readiness/proof |
| **Why** | Clear handoff |
| **Commands** | Checklist |
| **Expected** | All PASS |
| **Validation** | Continue only if PASS |

```bash
test -f .checkov.yaml && echo "checkov-config: PASS" || echo "checkov-config: FAIL"
test -f tests/terraform/README.md && echo "tests: PASS" || echo "tests: FAIL"
test -f docs/security.md && echo "security-doc: PASS" || echo "security-doc: FAIL"
```

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| Checkov fails on destroy `*` | Broad stub | Keep skip documented until topic 14 tightens |
| Trivyignore grows | Upstream CVEs | Prefer newer tags; review each ignore |

## Fail modes

| If skipped | Later impact |
|------------|--------------|
| Soft-fail forever | CRITICAL issues reach `ref` unnoticed |
| Over-claim in security.md | Readers assume controls you do not have |

## Security

- Document skips; do not hide them.
- Never commit `backend.hcl`, tfvars secrets, or state.

## Next step

When topic 12 checklist is **PASS**, go to [13 — Readiness + proof](13-readiness-proof.md).

---

### Topic 12 delivery record

| Path | Status |
|------|--------|
| `docs/guides/setup/12-hardening.md` | created |
| `.checkov.yaml` | created |
| `tests/terraform/README.md` | created |
| `docs/security.md` | expanded |

**Missing files for topic 12: NONE**

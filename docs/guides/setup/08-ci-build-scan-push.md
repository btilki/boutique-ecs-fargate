# 08 — CI build-scan-push

## Purpose

Add GitHub Actions workflows that **build** Online Boutique from the GitHub release tag (Artifact Registry anonymous pulls are denied), scan with Trivy (fail on CRITICAL/HIGH), and push to ECR with an immutable tag. Record digests for Terraform image overrides.

## When to use

After [07 — Boutique core services](07-boutique-core-services.md). Before [09 — CI deploy](09-ci-deploy.md).

## Prerequisites

| Need | Notes |
|------|--------|
| Topics 04 + 07 | ECR repos + (optional) running public-image services |
| GitHub remote | Actions enabled on the repo |
| OIDC | `gha_push_role_arn` from Terraform |

## Context

FR-03: build/scan/push with digest discipline. Cosign remains optional (open question). This workflow **does not deploy** — that is topic 09 ([ADR-0002](../../adr/0002-ci-deploys-unlike-eks-gitops.md)).

**Proof reminders**
- **O02** — Trivy / Checkov green (or intentional fail) in Actions
- **P06** — ECR image with digest / immutable tag

## Steps

### Step 1 — Set GitHub Actions variable for push role

| | |
|--|--|
| **Goal** | `AWS_ROLE_GHA_PUSH_ARN` = push role |
| **Why** | OIDC assume role in `build-scan-push` |
| **Commands** | See below |
| **Expected** | Variable visible in repo settings |
| **Validation** | Value matches Terraform output |

```bash
terraform -chdir=terraform/envs/ref output -raw gha_push_role_arn
```

#### Manual — GitHub Actions variable (required)

1. Copy the ARN from the command above.
2. GitHub → your `boutique-ecs-fargate` repo → **Settings**.
3. Left sidebar → **Secrets and variables** → **Actions**.
4. Open the **Variables** tab (not Secrets).
5. **New repository variable**:
   - Name: `AWS_ROLE_GHA_PUSH_ARN`
   - Value: paste the full role ARN (`arn:aws:iam::…:role/…-gha-…`)
6. Save.
7. Confirm topic 04 tfvars `github_org` / `github_repo` / `github_branch` match this GitHub repo and the branch you push workflows to.

### Step 2 — Verify workflow files

| | |
|--|--|
| **Goal** | Workflows present on default branch |
| **Why** | Actions only run committed YAML |
| **Commands** | See below |
| **Expected** | Files exist |
| **Validation** | `workflows: OK` |

```bash
test -f .github/workflows/ci-terraform.yml
test -f .github/workflows/build-scan-push.yml
test -f .github/trivy/upstream-mirror.trivyignore
echo "workflows: OK"
```

Commit and push if not already on the remote (`git push` so Actions can see the YAML on the default branch).

### Step 3 — Run build-scan-push

| | |
|--|--|
| **Goal** | Green matrix push for Boutique images (core + gRPC deps) |
| **Why** | ECR pins for digest-based deploys |
| **Commands** | GUI: Actions → build-scan-push → Run workflow |
| **Expected** | All matrix jobs green; digests in logs/artifacts |
| **Validation** | Capture **O02** (scan) and **P06** (ECR) |

#### Manual — run the workflow (GUI)

1. GitHub → repo → **Actions**.
2. Left list → **build-scan-push** (workflow name from `build-scan-push.yml`).
3. **Run workflow** → branch = `main` (or your `github_branch`) → **Run workflow**.
4. Open the run → wait for all matrix jobs to finish green (`upstream_version` default `v0.10.5`).
5. Capture **O02** (Trivy/scan step green) → `assets/images/proof-o02-scan-gate.png`.
6. AWS Console → **ECR** → open `boutique-ecs-fargate/frontend` (or any core repo) → **Images** → copy digest / immutable tag → capture **P06** → `assets/images/proof-06-ecr-digest.png`.

```bash
# Optional CLI if gh is installed:
# gh workflow run build-scan-push.yml
# gh run watch
```

### Step 4 — Point Terraform at ECR digests (recommended)

| | |
|--|--|
| **Goal** | Override `image_*` variables with `repo@sha256:…` |
| **Why** | Leave public bootstrap tags behind |
| **Commands** | Update gitignored tfvars / document digests |
| **Expected** | Next apply uses ECR digests |
| **Validation** | Task definitions show ECR URIs |

#### Manual — write digests into tfvars and images.yaml

1. ECR Console → repository `boutique-ecs-fargate/frontend` → **Images** → copy **Image digest** (`sha256:…`).
2. Build the full URI:
   `<ACCOUNT_ID>.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/frontend@sha256:…`
3. Open **gitignored** `terraform/envs/ref/terraform.tfvars` and set (repeat for each service you care about):

```hcl
image_frontend = "<ACCOUNT>.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/frontend@sha256:...."
```

4. Edit `services/images.yaml` so committed pins match those digests (no credentials in that file).
5. `terraform apply` so running task definitions pick up ECR images before topic 09 deploys.

### Step 5 — Topic 08 gate checklist

| | |
|--|--|
| **Goal** | PASS before deploy workflow |
| **Why** | Clear handoff |
| **Commands** | Checklist |
| **Expected** | All PASS |
| **Validation** | Continue only if PASS |

```bash
test -f .github/workflows/build-scan-push.yml && echo "workflow: PASS" || echo "workflow: FAIL"
# After a green run:
aws ecr describe-images --repository-name boutique-ecs-fargate/frontend --region eu-central-1 \
  --query 'imageDetails[0].imageDigest' --output text
```

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `Not authorized to perform sts:AssumeRoleWithWebIdentity` | Wrong org/repo/branch in OIDC | Fix tfvars; re-apply topic 04 IAM |
| Trivy fails | Upstream CVE | Upgrade tag, or document ignore in `.github/trivy/` with topic 12 review |
| ECR push denied | Wrong role / repo name | Confirm `NAME_PREFIX` matches ECR module |

## Fail modes

| If skipped | Later impact |
|------------|--------------|
| Stay on public tags only | Weak supply-chain story; no ECR proof |
| Scan soft-fail forever | CRITICAL images reach `ref` |

## Security

- OIDC only — no long-lived AWS keys in GitHub.
- Do not paste ECR auth tokens into docs.
- Review trivyignores in topic 12 — keep them minimal.

## Next step

When topic 08 checklist is **PASS**, go to [09 — CI deploy](09-ci-deploy.md).

---

### Delivery report (Phase B — topic 08)

| Path | Status |
|------|--------|
| `docs/guides/setup/08-ci-build-scan-push.md` | created |
| `.github/workflows/ci-terraform.yml` | created |
| `.github/workflows/build-scan-push.yml` | created |
| `.github/workflows/README.md` | created |
| `.github/trivy/upstream-mirror.trivyignore` | created |

**Missing files for topic 08: NONE**
**Running the workflow** is Phase C — not executed in this authoring step.

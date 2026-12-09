# 01 — Prerequisites

## Purpose

Validate your workstation, AWS account access, and GitHub readiness **before** repo skeleton work or any `terraform apply`. This topic does **not** create billable AWS resources.

## When to use

First topic in the rebuild path. Complete it before [02 — Repo foundation](02-repo-foundation.md).

## Prerequisites

| Need | Notes |
|------|--------|
| macOS, Linux, or Windows WSL2 | bash or zsh |
| Permission to install CLIs | Homebrew, apt, or corporate-approved binaries |
| AWS account | Rights later for VPC, ECS, ECR, ALB, ACM, IAM OIDC (admin or equivalent) |
| GitHub account | Ability to host this repo and enable Actions |

## Context

Late failures on OIDC, region mismatch, or missing Docker burn time in topics 04–09. Checking tools and identity now keeps the rest of [setup](README.md) predictable. Stack choices: [architecture](../../architecture.md) · [ADR-0001](../../adr/0001-fargate-not-ec2.md) · [ADR-0002](../../adr/0002-ci-deploys-unlike-eks-gitops.md).

Exact patch versions: `TBD (look up)` when you pin them in topic 02 / Terraform `versions.tf`. Minimums from project context apply below.

Before topic 04, jot these in a private note (you will reuse them in tfvars and GitHub):

| Decision | Example / how to choose |
|----------|-------------------------|
| AWS account ID | Console account menu or `aws sts get-caller-identity` |
| Login method | SSO profile name (preferred) or IAM keys |
| GitHub owner | User or org slug (not a full URL) |
| Repo name | Usually `boutique-ecs-fargate` |
| Default branch | Usually `main` |
| Storefront hostname | `boutique-ecs.biroltilki.art` (decided) |
| DNS path | Namecheap (external) — Path B in topic 05; `route53_zone_id = ""` |

## Steps

### Step 1 — Confirm shell and repo root

| | |
|--|--|
| **Goal** | Work from the `boutique-ecs-fargate` repository root |
| **Why** | Later relative paths (`docs/guides/setup/…`) assume this root |
| **Commands** | See below |
| **Expected** | `Darwin` or `Linux`; setup index OK |
| **Validation** | `repo spine: OK` |

```bash
uname -s
echo "$SHELL"
pwd
test -f docs/guides/setup/README.md && echo "setup index: OK"
test -f README.md && test -f docs/architecture.md && echo "repo spine: OK"
```

If you do not have a clone yet, open the local working tree that already contains `docs/guides/setup/`. Create or link the GitHub remote in topic 02 if needed. Do not invent a public clone URL.

### Step 2 — Install or verify core CLIs

| | |
|--|--|
| **Goal** | Terraform, AWS CLI, Git, Docker available |
| **Why** | Topics 03–09 call these tools |
| **Commands** | See below |
| **Expected** | Versions print without “command not found” |
| **Validation** | Each `--version` exits 0 |

Minimums (pins refined later):

| Tool | Minimum |
|------|---------|
| Terraform | ≥ 1.9 |
| AWS CLI | 2.x |
| Git | 2.x |
| Docker | 20.x+ (or compatible engine for image workflows) |

```bash
terraform version
aws --version
git --version
docker version
```

Install with your normal package manager if missing. Re-run the version commands until they succeed.

Optional but useful later:

```bash
gh --version || echo "gh optional for this topic"
```

### Step 3 — Confirm AWS identity and region

| | |
|--|--|
| **Goal** | Authenticated AWS caller; default region awareness for `eu-central-1` |
| **Why** | All reference resources target `eu-central-1` |
| **Commands** | See below |
| **Expected** | Account and ARN printed; no access errors |
| **Validation** | `aws sts get-caller-identity` succeeds |

```bash
aws sts get-caller-identity
aws configure get region || true
export AWS_REGION=eu-central-1
export AWS_DEFAULT_REGION=eu-central-1
echo "Using region: $AWS_REGION"
```

Use SSO, exported keys, or your org’s approved login. **Do not** commit credentials. Do not create VPC/ECS/ALB in this topic.

#### Manual — AWS sign-in (pick one)

**Path A — AWS IAM Identity Center (SSO)**

1. Open your org’s AWS access portal URL (from your admin).
2. Sign in → pick the account you will use for this reference.
3. Choose a role with rights for VPC, ECS, ECR, ELB, ACM, IAM, Secrets Manager, CloudWatch (AdministratorAccess is fine for a short-lived reference).
4. On your workstation, configure the AWS CLI for that SSO profile (`aws configure sso` or your org’s docs), then:

```bash
export AWS_PROFILE=<your-sso-profile>
aws sts get-caller-identity
```

5. Optional Console check: open [AWS Console](https://console.aws.amazon.com/) → top bar region → **Europe (Frankfurt)** `eu-central-1`. Confirm you land in the same account ID as the CLI.

**Path B — IAM user access keys (only if SSO is unavailable)**

1. Console → **IAM** → **Users** → your user → **Security credentials** → create access key (CLI).
2. `aws configure` locally (never commit the key).
3. Prefer deleting/rotating the key after the reference is torn down.

### Step 4 — Confirm GitHub readiness

| | |
|--|--|
| **Goal** | You can host this project and use Actions |
| **Why** | OIDC deploy and workflows need a GitHub repo ([ADR-0002](../../adr/0002-ci-deploys-unlike-eks-gitops.md)) |
| **Commands** | GUI + optional CLI |
| **Expected** | Repo exists or you know where you will create it under your user/org |
| **Validation** | You can open the GitHub repo settings page (or plan Path B: create in topic 02) |

**Path A — remote already exists**

```bash
git remote -v
# Expect origin pointing at github.com/<owner>/boutique-ecs-fargate (or your chosen name)
```

**Path B — no remote yet**

Plan to create `boutique-ecs-fargate` on GitHub in topic 02. Record intended owner:

```bash
echo "Intended GitHub owner/repo: <GITHUB_OWNER>/boutique-ecs-fargate"
```

Replace `<GITHUB_OWNER>`. Do not invent a URL you do not control.

#### Manual — GitHub readiness (GUI)

1. Sign in at [github.com](https://github.com).
2. Confirm you can create a repository under your user **or** the org you will use as `<GITHUB_OWNER>`.
3. Org case: Settings → Member privileges / Actions policies — Actions must be allowed for the repo you create in topic 02.
4. Record the owner string you will put in `github_org` later (topic 04 tfvars). Example shape: `my-user` or `my-org` (not the full URL).

### Step 5 — Confirm Docker can run a hello container

| | |
|--|--|
| **Goal** | Container engine works for later build/push flows |
| **Why** | Topic 08 builds or retags images |
| **Commands** | See below |
| **Expected** | Hello container runs |
| **Validation** | Command exits 0 |

```bash
docker run --rm hello-world
```

### Step 6 — Record prerequisite checklist

| | |
|--|--|
| **Goal** | Explicit pass/fail before topic 02 |
| **Why** | Clear gate for Phase C bootstrap later |
| **Commands** | Checklist echo |
| **Expected** | All lines `PASS` |
| **Validation** | You only continue if all PASS |

```bash
echo "CLI terraform: $(terraform version -json 2>/dev/null | head -c 1 >/dev/null && echo PASS || echo FAIL)"
command -v aws >/dev/null && echo "CLI aws: PASS" || echo "CLI aws: FAIL"
command -v git >/dev/null && echo "CLI git: PASS" || echo "CLI git: FAIL"
command -v docker >/dev/null && echo "CLI docker: PASS" || echo "CLI docker: FAIL"
aws sts get-caller-identity >/dev/null && echo "AWS auth: PASS" || echo "AWS auth: FAIL"
test -f docs/guides/setup/README.md && echo "Setup index: PASS" || echo "Setup index: FAIL"
```

Fix any `FAIL` before [02 — Repo foundation](02-repo-foundation.md).

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `terraform: command not found` | Not installed / not on PATH | Install Terraform ≥ 1.9; restart shell |
| `aws: command not found` | AWS CLI missing | Install AWS CLI v2 |
| `Unable to locate credentials` | Not logged in | Configure SSO or keys; retry `get-caller-identity` |
| `docker` permission denied | Daemon or group | Start Docker Desktop / add user to docker group |
| Wrong directory | Nested path | `cd` to tree that contains `docs/guides/setup/` |

## Fail modes

| If skipped or wrong | Later impact |
|---------------------|--------------|
| No AWS auth | Topics 03–04 cannot create state or foundation |
| Terraform &lt; 1.9 | Version constraints fail in `envs/ref` |
| No Docker | Topic 08 image workflows block |
| No GitHub plan | OIDC trust and Actions cannot be wired |

## Security

- Never commit AWS access keys, SSO tokens, or GitHub PATs.
- Prefer AWS SSO or short-lived credentials over long-lived keys.
- This topic must not create IAM users for CI — OIDC comes in topic 04.

## Next step

When all checklist lines are **PASS**, go to [02 — Repo foundation](02-repo-foundation.md).

---

### Delivery report (Phase B — topic 01)

| SETUP_REQUIRED for topic 01 | Status |
|-----------------------------|--------|
| `docs/guides/setup/01-prerequisites.md` | created |
| Other inventory rows owned by 02+ | deferred to their topics |

**Missing files for topic 01: NONE**

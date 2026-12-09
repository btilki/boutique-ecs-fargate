# 04 — Network, ECS, ECR, IAM

## Purpose

Provision the AWS foundation for env `ref`: VPC (2 AZ, single NAT), ECS Fargate cluster, ECR repos for the core path, and GitHub Actions OIDC roles (push / deploy / destroy). No ALB and no Boutique services yet.

## When to use

After [03 — Remote state](03-remote-state.md). Before [05 — ALB, DNS, TLS](05-alb-dns-tls.md).

## Prerequisites

| Need | Notes |
|------|--------|
| Topic 03 | Remote state init works; `terraform/backend.hcl` present and gitignored |
| GitHub identity | Know `<GITHUB_OWNER>` for OIDC trust |
| Budget | NAT Gateway (+ later ALB/Fargate) — confirm before apply; teardown is topic 14 |

## Context

First high-cost apply. Fargate-only cluster ([ADR-0001](../../adr/0001-fargate-not-ec2.md)). CI will deploy via OIDC ([ADR-0002](../../adr/0002-ci-deploys-unlike-eks-gitops.md)). Deploy/destroy IAM policies start as stubs and tighten in topics 09 / 14.

**Important — you do not click-create the foundation in Console.** Terraform creates the VPC, NAT, ECS cluster, ECR repositories, and GitHub OIDC provider/roles. Use Console only to **verify** after apply (and for screenshots later).

## Steps

### Step 1 — Review modules and create tfvars (manual edit)

| | |
|--|--|
| **Goal** | Confirm modules exist; set `github_org` locally |
| **Why** | Wrong OIDC subject is painful after Actions exist |
| **Commands** | See below |
| **Expected** | `tfvars` present and gitignored |
| **Validation** | `layout: OK` |

```bash
cd "$(git rev-parse --show-toplevel)"

ls terraform/modules/vpc terraform/modules/ecr \
   terraform/modules/ecs_cluster terraform/modules/iam_github_oidc

test -f terraform/envs/ref/main.tf
cp terraform/envs/ref/terraform.tfvars.example terraform/envs/ref/terraform.tfvars
# Edit: github_org = "<GITHUB_OWNER>"

git check-ignore -q terraform/envs/ref/terraform.tfvars && echo "tfvars ignored: OK"
echo "layout: OK"
```

#### Manual — fill `terraform.tfvars`

1. `cp terraform/envs/ref/terraform.tfvars.example terraform/envs/ref/terraform.tfvars`
2. Open the file in your editor (VS Code / Cursor is fine).
3. Set each field:

| Key | Set to | Notes |
|-----|--------|-------|
| `github_org` | Your GitHub user or org slug | Same as topic 02 owner — **required** before apply |
| `github_repo` | Exact repo name | Usually `"boutique-ecs-fargate"` |
| `github_branch` | Branch Actions will use | Usually `"main"` |
| `name_prefix` | Leave default unless renaming everything | Default `boutique-ecs-fargate` |
| `vpc_cidr` | Leave `10.40.0.0/16` unless it conflicts | |
| `hostname` | `boutique-ecs.biroltilki.art` | Decided; required before topic 05 apply |
| `route53_zone_id` | `""` | Namecheap DNS — Path B manual CNAMEs in topic 05 |

4. Example shape after edit:

```hcl
github_org    = "your-github-login"
github_repo   = "boutique-ecs-fargate"
github_branch = "main"
hostname        = "boutique-ecs.biroltilki.art"
route53_zone_id = ""   # Namecheap — ACM + storefront CNAMEs in topic 05
```

5. Save. Run `git check-ignore -q terraform/envs/ref/terraform.tfvars` — must exit 0. Never commit this file.

### Step 2 — Plan foundation

| | |
|--|--|
| **Goal** | Review plan before create |
| **Why** | NAT and OIDC are easy to mis-scope |
| **Commands** | See below |
| **Expected** | Plan shows VPC, ECS cluster, ECR repos, OIDC roles — **no** ALB/services |
| **Validation** | You reviewed the plan; exit 0 |

```bash
cd terraform/envs/ref
terraform init -input=false -backend-config=../../backend.hcl
terraform plan -input=false -out=tfplan
cd ../../..
```

### Step 3 — Apply foundation

| | |
|--|--|
| **Goal** | Create VPC, cluster, ECR, OIDC |
| **Why** | Required for topics 05–09 |
| **Commands** | See below |
| **Expected** | Apply complete; outputs printed |
| **Validation** | `aws ecs describe-clusters` shows cluster |

```bash
cd terraform/envs/ref
terraform apply -input=false tfplan
terraform output
cd ../../..

CLUSTER=$(terraform -chdir=terraform/envs/ref output -raw ecs_cluster_name)
aws ecs describe-clusters --clusters "$CLUSTER" --region eu-central-1 \
  --query 'clusters[0].status' --output text
```

### Step 4 — Verify networking and ECR

| | |
|--|--|
| **Goal** | Subnets and repos exist |
| **Why** | Catch partial applies early |
| **Commands** | See below |
| **Expected** | VPC id + five ECR URLs |
| **Validation** | `foundation: OK` |

```bash
terraform -chdir=terraform/envs/ref output -raw vpc_id
terraform -chdir=terraform/envs/ref output -json ecr_repository_urls
echo "foundation: OK"
```

#### Manual — Console verification (after apply)

Do **not** press “Create cluster” or “Create repository” here. Only inspect what Terraform made.

1. Console → region **Europe (Frankfurt)** `eu-central-1`.
2. **VPC** → **Your VPCs** → find name containing `boutique-ecs-fargate` → note VPC ID matches `terraform output vpc_id`.
3. **VPC** → **NAT gateways** → one available NAT in a public subnet (cost driver).
4. **Elastic Container Service** → **Clusters** → open `boutique-ecs-fargate-ref` (or your `ecs_cluster_name` output) → status **Active**; capacity providers include FARGATE (and FARGATE_SPOT if enabled).
5. **Elastic Container Registry** → **Repositories** → expect five names under `boutique-ecs-fargate/…` (frontend, productcatalog, cart, checkout, redis-cart).
6. **IAM** → **Identity providers** → `token.actions.githubusercontent.com` present.
7. **IAM** → **Roles** → find `…-gha-ecr-push`, `…-gha-ecs-deploy`, `…-gha-destroy` (exact names from outputs). Open trust policy → federated principal is the GitHub OIDC provider; `sub` matches your repo. Repos created after 2026-07-15 use the immutable form `repo:ORG@OWNER_ID/REPO@REPO_ID:…` — set `github_owner_id` / `github_repository_id` in tfvars (`gh api repos/OWNER/REPO --jq '{owner_id:.owner.id,repo_id:.id}'`).

Optional later proof crop: ECS cluster page (feeds readiness / screenshots).

### Step 5 — Topic 04 gate checklist

| | |
|--|--|
| **Goal** | Explicit PASS before topic 05 |
| **Why** | Clear handoff |
| **Commands** | Checklist |
| **Expected** | All PASS |
| **Validation** | Continue only if all PASS |

```bash
test -n "$(terraform -chdir=terraform/envs/ref output -raw vpc_id 2>/dev/null)" && echo "vpc: PASS" || echo "vpc: FAIL"
test -n "$(terraform -chdir=terraform/envs/ref output -raw ecs_cluster_name 2>/dev/null)" && echo "ecs: PASS" || echo "ecs: FAIL"
test -n "$(terraform -chdir=terraform/envs/ref output -raw gha_push_role_arn 2>/dev/null)" && echo "oidc: PASS" || echo "oidc: FAIL"
```

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `github_org` empty | tfvars not set | Edit `terraform.tfvars` |
| OIDC provider already exists | Prior stack | Import or rename; one provider per account URL is typical |
| NAT EIP limit | Account quota | Request limit or free unused EIPs |
| Backend init fails | Topic 03 incomplete | Finish remote state first |

## Fail modes

| If skipped / wrong | Later impact |
|--------------------|--------------|
| No private subnets | Tasks cannot follow private + NAT design |
| Mutable ECR / no scan | Weak image discipline for topic 08 |
| Open OIDC `sub` | Any repo branch could push/deploy — keep branch pin on deploy/destroy |

## Security

- Never commit `terraform.tfvars` or `backend.hcl`.
- Destroy role is intentionally wide for full-stack destroy — use only via manual destroy workflow (topic 14).
- Deploy policy starts narrow and is used by topic 09 Actions.

## Next step

When the topic 04 checklist is **PASS**, go to [05 — ALB, DNS, TLS](05-alb-dns-tls.md).

---

### Delivery report (Phase B — topic 04)

| Path | Status |
|------|--------|
| `docs/guides/setup/04-network-ecs-ecr-iam.md` | created |
| `terraform/modules/vpc/*` | created |
| `terraform/modules/ecr/*` | created |
| `terraform/modules/ecs_cluster/*` | created |
| `terraform/modules/iam_github_oidc/*` | created |
| `terraform/envs/ref/main.tf` | created |
| `terraform/envs/ref/variables.tf` | created |
| `terraform/envs/ref/outputs.tf` | created |
| `terraform/envs/ref/terraform.tfvars.example` | created |
| `terraform/envs/ref/versions.tf` | updated (tls provider) |

**Missing files for topic 04: NONE**
**Note:** `terraform apply` is Phase C — not run in this authoring step.

# Setup guide (topics 01–14)

This directory is the step-by-step rebuild path for the closed ECS Fargate reference. Follow topics in order. After teardown there is no live AWS stack; these guides describe a new provision-and-teardown cycle.

Related: [getting started](../getting-started.md) · [implementation plan](../implementation-plan.md) · [architecture](../../architecture.md) · [operations](../../operations.md) · [security](../../security.md) · [deployment](../deployment.md)

**Authority:** During bootstrap, this directory overrides shorter guide stubs for CLI commands and step order. Module READMEs under `terraform/` and `services/` remain the file-level map.

**Template:** Every `NN-*.md` body (Phase B) must follow [`../universal-guide-template.md`](../universal-guide-template.md).

## Phase A status — catalog freeze

| Item | Value |
|------|--------|
| Source | Planning catalog in [implementation-plan.md](../implementation-plan.md) |
| Inventory | Required Files Inventory in the same plan — **reused; no delta in Phase A** |
| Topic count | **14** (01–14) |
| Optional out of catalog | Full 11 Boutique services, cosign, ElastiCache, ADOT/X-Ray — only if you expand this catalog later with explicit approval |

Catalog **frozen** (Phase A approved 2026-12-06). Phase B authors one topic body at a time.

## Topic sequence

| # | Topic | Guide | Depends on | Outline (Phase B will expand) | Status |
|---|--------|-------|------------|-------------------------------|--------|
| 01 | Prerequisites | [01-prerequisites.md](01-prerequisites.md) | — | Tools, AWS account, GitHub repo, CLI checks | ✅ approved |
| 02 | Repo foundation | [02-repo-foundation.md](02-repo-foundation.md) | 01 | Skeleton dirs, Makefile, ignore, pre-commit, LICENSE | ✅ approved |
| 03 | Terraform remote state | [03-remote-state.md](03-remote-state.md) | 02 | S3 + `use_lockfile`; `backend.hcl.example` | ✅ approved |
| 04 | Network, ECS, ECR, IAM | [04-network-ecs-ecr-iam.md](04-network-ecs-ecr-iam.md) | 03 | VPC, ECS cluster, ECR, GitHub OIDC roles | ✅ approved |
| 05 | ALB, DNS, TLS | [05-alb-dns-tls.md](05-alb-dns-tls.md) | 04 | ALB, ACM, hostname, HTTPS listener | ✅ approved |
| 06 | Secrets | [06-secrets.md](06-secrets.md) | 04 | Secrets Manager / SSM; task secret refs | ✅ approved |
| 07 | Boutique core services | [07-boutique-core-services.md](07-boutique-core-services.md) | 05, 06 | Core services + Service Connect + scaling stubs | ✅ approved |
| 08 | CI build-scan-push | [08-ci-build-scan-push.md](08-ci-build-scan-push.md) | 04, 07 | GHA → Trivy → ECR digest/tag | ✅ approved |
| 09 | CI deploy | [09-ci-deploy.md](09-ci-deploy.md) | 08 | OIDC deploy; rolling update; revision wait | ✅ approved |
| 10 | Blue/green | [10-blue-green.md](10-blue-green.md) | 09 | Frontend native blue/green + rollback | ✅ approved |
| 11 | Observability | [11-observability.md](11-observability.md) | 07 | Logs, Container Insights, alarms, dashboard | ✅ approved |
| 12 | Hardening | [12-hardening.md](12-hardening.md) | 09, 11 | Checkov, SG/IAM review, retention, Spot notes | ✅ |
| 13 | Readiness + proof | [13-readiness-proof.md](13-readiness-proof.md) | 10–12 | Proof set P02–P07 (+ optionals); README proof | ✅ |
| 14 | Teardown | [14-teardown.md](14-teardown.md) | 03+ (any paid stack) | Destroy workflow; **reference (torn down)**; P08 | ✅ |

Complete **01 → 14** in order for the closed reference. Topic 14 may run early if you abort, but still follow the ordered destroy steps in the teardown runbook (authored with topic 14).

## Conventions (short)

| Item | Value |
|------|--------|
| Region | `eu-central-1` |
| Env | single `ref` (`terraform/envs/ref`) |
| Hard rules | **No Kubernetes**; CI **does** deploy via OIDC ([ADR-0002](../../adr/0002-ci-deploys-unlike-eks-gitops.md)); Fargate only ([ADR-0001](../../adr/0001-fargate-not-ec2.md)) |
| Discovery | Service Connect ([ADR-0003](../../adr/0003-service-connect.md)) |
| Progressive delivery | Native blue/green on frontend ([ADR-0004](../../adr/0004-blue-green-native-vs-codedeploy.md)) |
| After proof | Topic 14 teardown to stop billables |

Proof checklist: [`../../proof-screenshots-checklist.md`](../../proof-screenshots-checklist.md). Screenshots: [`assets/images/`](../../../assets/images/).

## Manual work vs Terraform (read this first)

Most of the AWS foundation is **not** clicked together in the Console. Terraform creates the VPC, ECS cluster, ECR repos, OIDC roles, ALB/ACM, secrets, Boutique services, and CloudWatch alarms. You run `terraform plan` / `apply` from topics 03–12 (and destroy in 14).

What **you** do by hand falls into a few buckets. Each topic expands the click path.

| Kind of work | Where | Topics |
|--------------|-------|--------|
| AWS login / account ready | AWS access portal or IAM user; Console region `Europe (Frankfurt)` | 01 |
| Fill local secrets (gitignored) | Edit `terraform/backend.hcl`, `terraform/envs/ref/terraform.tfvars` | 03, 04, 05 |
| Create GitHub repo + push | GitHub website | 02 |
| Manual DNS (if no Route53 zone in-account) | ACM Console validation CNAMEs + your DNS host for the storefront name | 05 |
| GitHub Actions variables / secrets | Repo → Settings → Secrets and variables → Actions | 08, 09, 14 |
| Run workflows | Actions → workflow → Run workflow | 08, 09, 14 |
| Browser storefront / cart proof | `https://<hostname>` | 07, 13 |
| Console verification + screenshots | ECS, ECR, ALB, IAM, CloudWatch, ACM | 04–14, proofs |
| Blue/green / rollback experiment | ECS Console (or circuit-breaker Path B) | 10 |
| Optional alarm test | CloudWatch Alarms | 11 |

**Do not** manually create a second VPC, ECS cluster, or ALB in the Console for this reference — that drifts from Terraform state. Use Console to **inspect**, **validate DNS**, and **capture proofs**.

Detailed click-paths and values to type live **inside each topic** under the **Manual** headings — follow the topic you are on; do not look for a separate settings file.

## Inventory (no Phase A delta)

Required files stay as listed under **Required Files Inventory** in [implementation-plan.md](../implementation-plan.md). Phase B materializes them per topic. Any later inventory change needs an explicit delta + your approval.

## Next after Phase A approval

1. **Phase B** — author **one** topic body at a time (start with `01-prerequisites.md`) + that topic’s SETUP_REQUIRED files.
2. **Phase C** — FC Bootstrap, one command cycle per turn.
3. **Phase D** — READY / NOT READY before Feature FC.

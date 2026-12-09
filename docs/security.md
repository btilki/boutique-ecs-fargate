# Security

How to read this page:

- **In the repo** — you can open a file and verify the claim directly.
- **Design intent** — this is what the design aims for, but it may still need a rebuild setting, a tighter IAM change, or an optional stretch (for example cosign) before you treat it as enforced everywhere.

Related: [architecture](architecture.md). Decisions: [ADR-0001](adr/0001-fargate-not-ec2.md) (Fargate only), [ADR-0002](adr/0002-ci-deploys-unlike-eks-gitops.md) (CI deploys), [ADR-0003](adr/0003-service-connect.md), [ADR-0004](adr/0004-blue-green-native-vs-codedeploy.md). Setup hardening gate: topic [12](guides/setup/12-hardening.md).

## Threat posture

**Design intent:** A low-cost **closed reference architecture** that uses production-oriented ECS and CI patterns in a single AWS account. It is not a multi-tenant SaaS and not a regulated production estate. The stack was deleted after proof, so today the repository is evidence and reusable configuration rather than a live target.

**In the repo:** Destroy is manual (`destroy.yml` confirm string). Deploy and destroy OIDC trust pins to the immutable GitHub `sub` for `main`. Pipelines that need AWS fail cleanly after teardown when roles and ECR are gone.

**Design intent:** People with cloud admin rights remain trusted. The focus is **who may push images**, **who may update ECS services**, and **how secrets enter tasks**—not a full zero-trust model against every insider.

## Identity and access

### In the repo

| Control | Where |
|---------|--------|
| GitHub Actions → AWS via **OIDC** (no long-lived CI keys) | `terraform/modules/iam_github_oidc/` · topics 04 / 09 |
| Deploy / destroy trust pinned to immutable `sub` (`repo:ORG@id/REPO@id:ref:refs/heads/main`) | OIDC module + setup topic 09 / 14 |
| Separate **execution** and **task** roles for Fargate | `terraform/modules/secrets/` · proof **O03** |
| Push role scoped to ECR; deploy role updates task definitions / services | IAM module policies · `.github/workflows/` |
| Frontend blue/green listener shifts use an ECS infrastructure LB role | ALB / ECS service modules · [ADR-0004](adr/0004-blue-green-native-vs-codedeploy.md) |

### Design intent

- Operators still run Terraform and hold AWS admin for bootstrap. That split is intentional and sits outside the deploy role: CI can push and update services on `main`, but day-0 VPC/OIDC changes stay human + Terraform.
- Destroy is service-scoped but still broad (`*` resources) so full `terraform destroy` works—manual confirm only, not multi-account tight.
- Tighten further (for example environment-scoped deploy roles) only if you promote this beyond a short-lived `ref`.

## Supply chain

### In the repo

**Registry and pins**

- ECR repos: scan-on-push; immutable tags on the push workflow — `terraform/modules/ecr/` · `.github/workflows/build-scan-push.yml`.
- Service pins live under `services/` (for example `services/images.yaml`) with digest / immutable tag preference — [pin matrix](architecture.md#pin-matrix).
- Prefer digest or immutable `git-sha` tags; never `:latest` as the source of truth.

**CI**

| Stage | What it does |
|-------|----------------|
| Terraform CI | `fmt` / `validate`; **Checkov** on `terraform/` (`.checkov.yaml` skips documented) — `ci-terraform.yml` |
| Build / scan / push | Build or retag → **Trivy** fails on **CRITICAL/HIGH** (documented ignore for Boutique `v0.10.5` bases) → ECR — `build-scan-push.yml` · proof **O02** |
| Deploy | OIDC assume role → register task definition revision → update service (rolling or frontend blue/green) — `deploy.yml` |
| Destroy | Manual workflow with confirm string — `destroy.yml` |

**Local:** `.pre-commit-config.yaml` runs gitleaks, private-key checks, and related hooks; `make test` / `make checkov` — [`tests/README.md`](../tests/README.md).

### Design intent

- Cosign sign/attest is **optional** for this reference (unlike AKS/EKS siblings that emphasize signing). Do not claim signatures in ECR unless you add the stretch.
- Trivyignore entries are reviewed for upstream Boutique bases—the gate stays on; zero findings is not claimed.
- Checkov reports findings; documented skips are hygiene, not a formal certificate.

## Runtime and progressive delivery

### In the repo

- Fargate only — no EC2 launch type ([ADR-0001](adr/0001-fargate-not-ec2.md)).
- Circuit breaker rollback on services; frontend uses ECS native **BLUE_GREEN** with dual target groups and bake time — [ADR-0004](adr/0004-blue-green-native-vs-codedeploy.md) · proof **P07**.
- CPU target tracking (70%, min 1 / max 2) on all Boutique services — `terraform/modules/ecs_service/`.
- East-west discovery via Service Connect / Cloud Map — [ADR-0003](adr/0003-service-connect.md).

### Design intent

- Native blue/green is a safe-promote control for frontend, not a pen-test or threat-hunting program.
- No Kubernetes admission (Kyverno, etc.)—there is no cluster API server in this design.

## Secrets

### In the repo

- Secrets Manager for redis password material; task definitions reference secrets by ARN — `terraform/modules/secrets/` · topic 06.
- Values are **not** committed; `terraform.tfvars` / `backend.hcl` stay gitignored.

### Design intent

- Redis may run without `requirepass` on private Service Connect in this short-lived reference. Enable password auth before exposing cart further.
- CI receives AWS credentials only via OIDC—not long-lived keys in GitHub secrets for deploy.

## Network and edge

### In the repo

| Layer | Evidence |
|-------|----------|
| **TLS** | ACM + ALB HTTPS listener; HTTP→HTTPS redirect — `terraform/modules/alb/` · topic 05 · proof **O04** / **P02** |
| **DNS** | Namecheap Path B (manual ACM CNAMEs + CNAME to ALB) for `boutique-ecs.biroltilki.art` — topic 05 |
| **Edge SG** | Public ALB 80/443 only |
| **Workloads** | Fargate tasks in private subnets; outbound via single NAT (default) |
| **East-west** | Task SG self-ref + Service Connect; backends not public |

### Design intent

- Single NAT is a cost trade-off, not a full security wall by itself.
- WAF, Shield Advanced, and multi-account SCPs are out of scope for this closed reference.
- NAT vs VPC endpoints remains an open architecture question.

## What is intentionally not claimed

This repo does **not** include:

- A root **`SECURITY.md`** with a public vulnerability contact process.
- SOC 2, ISO, formal pen-test results, or ongoing red-team work.
- Cosign sign/attest or admission-time signature enforcement (optional stretch only).
- Org-SCP / least-privilege destroy suitable for multi-account production.
- Always-on SLA, 24×7 paging, or SNS actions on CloudWatch alarms in `ref`.
- Zero Trivy findings on upstream Boutique bases.
- A live, watched production edge (the reference was **torn down**).

Scope and rebuild: [README](../README.md) and [architecture](architecture.md). Historical FC notes (optional): [security-fc-review.md](security-fc-review.md).

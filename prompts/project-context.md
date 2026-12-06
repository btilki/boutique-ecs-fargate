# Project context (single source of truth)

Fill / confirm via **`pi/pi-project-prompt.md`** (light gate). Later prompts **must read this file** and must **not** restate or invent conflicting identity, stack, or path facts. When a decision changes, update this file and note it in `status-ledger.md`.

Pre-filled from `docs/ecs-proje-onerisi.md` for review — Birol must still **Approved** before Structure.

## Identity

| Field | Value |
|-------|-------|
| Project name | `boutique-ecs-fargate` |
| Project / local path | `Documents/projects/boutique-ecs-fargate` |
| Repo URL (if any) | `TBD` (local git only for now; no remote required to start) |
| One-line summary | AWS-native ECS Fargate platform for Google Online Boutique: Terraform, Service Connect, ALB, ECR, GitHub Actions OIDC, rolling + blue/green, CloudWatch. |
| Project type | `platform / IaC` (ECS platform reference) |
| Primary audience | `platform / DevOps employers (portfolio); self as operator` |
| Target maturity | `production-pilot` (short live window, then torn down) |
| Documentation language(s) | `English` for repo docs; Turkish guides allowed under `docs/` when noted |
| Primary coding language(s) | `HCL (Terraform)`, workflow YAML, shell; app images from upstream Boutique |

## Outcomes

**What we are building** (2–4 sentences, outcomes not tool dumps):

A reference AWS ECS Fargate platform that runs Online Boutique without Kubernetes. Git produces images and task definition revisions; ECS service updates happen via AWS-native deploy (rolling by default; blue/green on selected services). Service Connect provides service discovery for gRPC-friendly Boutique services. The project completes the multi-cloud Boutique series alongside GKE SRE, AKS DevSecOps, and EKS GitOps.

**Business value**

- Primary: Close the ECS/Fargate gap on the portfolio for Germany/EU DevOps roles.
- Secondary: Demonstrate conscious platform choice (ECS vs EKS) with ADRs and proof artifacts.

## Requirements (IDs stay stable)

### Functional

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-01 | Deploy Boutique core (frontend, productcatalog, cart, checkout, redis-cart) on ECS Fargate behind ALB HTTPS | Must |
| FR-02 | Service Connect namespace for inter-service discovery | Must |
| FR-03 | Terraform manages VPC, ECS, ALB, ECR, IAM OIDC, secrets wiring | Must |
| FR-04 | GitHub Actions builds, scans (Trivy), pushes to ECR, deploys new task definition revisions via OIDC | Must |
| FR-05 | Rolling deploy for most services; blue/green for frontend (or one backend) with documented rollback | Must |
| FR-06 | CloudWatch logs, Container Insights, and core alarms (5xx, health, CPU/memory) | Must |
| FR-07 | Service Auto Scaling on CPU and/or ALB RequestCount | Should |
| FR-08 | Documented teardown (`terraform destroy`) and proof screenshot set before destroy | Must |

### Non-functional

| Category | Requirement |
|----------|-------------|
| Security | OIDC only (no static AWS keys); least-privilege task vs execution roles; ECR scan-on-push; Checkov/tfsec on Terraform; no secrets in Git |
| Observability | CloudWatch-first; optional ADOT/X-Ray on frontend + 1–2 services |
| Maintainability | Modular Terraform; English docs; ADRs for Fargate, CI-deploys, Service Connect, blue/green |
| Cost | Small task sizes, desiredCount=1, single NAT, short live window, then destroy |
| Availability | Multi-AZ ALB; private tasks; HA ingress with cost-aware compute |

## Stack / framework

| Layer | Choice | Notes / version |
|-------|--------|-----------------|
| Cloud | AWS | `eu-central-1` |
| Orchestration | **ECS Fargate** | No EC2 launch type; **no Kubernetes** |
| IaC | Terraform | ≥ 1.9; AWS provider current major |
| GitOps | **none** (AWS-native ECS deploy) | Contrast with boutique-eks-gitops |
| CI | GitHub Actions | OIDC to AWS; deploy workflows in-repo |
| App / framework | Google Online Boutique | Upstream images; digest pin |
| Registry | ECR | Immutable tags / sha256 digests |
| Observability | CloudWatch (+ optional ADOT/X-Ray) | Container Insights |
| Policy / admission | IAM + SG + image scan | No Kyverno/OPA admission |
| Secrets | Secrets Manager and/or SSM SecureString | Task definition `secrets` |
| Discovery | ECS Service Connect (+ Cloud Map) | gRPC-friendly |
| Edge | ALB + ACM | HTTP→HTTPS redirect |

## Environments

| Name | Purpose | Notes |
|------|---------|-------|
| `ref` | Single reference environment | No stage/prod namespace game required |

## Layout (set by `pi-repository-structure-prompt`; leave blank until then)

Keep defaults below until Structure runs. Structure owns filling the rest.

| Role | Path in repo |
|------|----------------|
| Docs root | `docs/` |
| Setup guides | `docs/setup/` *(owned by Setup Guide prompt)* |
| Operations / runbooks | `TBD` |
| Architecture | `TBD` |
| Implementation plan | `TBD` |
| ROADMAP | `TBD` |
| Infrastructure | `TBD` (expect `terraform/`) |
| Platform / add-ons | `TBD` |
| Applications | `TBD` (task defs / service defs) |
| Environments / overlays | `TBD` (e.g. `terraform/envs/ref/`) |
| CI workflows | `TBD` (expect `.github/workflows/`) |
| Scripts / tests | `TBD` |
| Prompt pack | `prompts/` |
| Screenshots / proof | `screenshots/` |

## Scope

**In scope:**

- ECS Fargate + Service Connect + ALB + ECR + Terraform + GHA OIDC
- Boutique core happy path; optional expansion toward more services
- Rolling + selected blue/green; CloudWatch alarms; autoscaling
- Proof screenshots, cost note, teardown

**Out of scope:**

- Kubernetes / EKS / Helm / Argo CD / Kyverno
- RDS (Boutique cart is Redis)
- Long-lived always-on prod account
- Static AWS access keys in CI

## Constraints & assumptions

| Type | Statement | Validate how |
|------|-----------|--------------|
| Constraint | No secrets or account IDs in the repo | Review + gitleaks/pre-commit later |
| Constraint | Short live window then destroy | README + teardown runbook |
| Constraint | Cost-aware: small tasks, one NAT | Terraform defaults + cost note |
| Assumption | Birol has AWS admin in a personal/sandbox account in `eu-central-1` | Confirm before apply |
| Assumption | GitHub repo will exist when CI is wired; local-only until then | Structure / Setup topics |

## Success criteria (project-level)

- [ ] HTTPS frontend health 200 on ALB
- [ ] Sepete ekle / checkout happy path on core services
- [ ] Green GHA pipeline: build → scan → push → deploy revision
- [ ] Blue/green proof + CloudWatch alarm proof
- [ ] Screenshot checklist complete before `terraform destroy`
- [ ] README marks reference (torn down) when destroyed

## Open questions

| Question | Needed before |
|----------|----------------|
| Exact Boutique image pins / which services in phase 2 vs 2b | architecture / setup topics |
| Native ECS blue/green vs CodeDeploy as primary path | architecture ADR |
| Domain + ACM certificate strategy (custom domain vs ALB DNS only) | setup networking / TLS |
| Redis as ECS task vs ElastiCache (phase 1 vs 2) | architecture |

## Approval log (optional mirror of ledger)

| Artifact | Status | Date |
|----------|--------|------|
| Master rules loaded | ⬜ | |
| Project context filled (light gate) | ⬜ | |
| Repository structure | ⬜ | |
| Architecture | ⬜ | |
| Planning (ROADMAP + plan) | ⬜ | |
| Documentation standards / catalog | ⬜ | |
| Project README | ⬜ | |
| Setup Phase A (catalog) | ⬜ | |
| Setup Phase B (all topics authored) | ⬜ | |
| Setup Phase D READY | ⬜ | |
| Milestone reviews (list) | ⬜ | |
| PF complete | ⬜ | |

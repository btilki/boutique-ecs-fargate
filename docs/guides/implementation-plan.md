# Implementation plan

Optional background on **how the build is sequenced**. This page is not a rebuild guide.

| Need | Go here |
|------|---------|
| Why a choice was made | [ADRs](../adr/README.md) |
| What the system is | [architecture](../architecture.md) |
| How to rebuild | [setup](setup/README.md) *(catalog after Setup Phase A)* |
| How to promote / deploy | [deployment](deployment.md) *(after Documentation / README gates)* |

> Series note: siblings use this file instead of a root `ROADMAP.md`. Progress tracking lives in the table below.

## Goal

Deliver a **closed reference** for Online Boutique on **ECS Fargate** where:

- **No Kubernetes** — Fargate + Service Connect ([ADR-0001](../adr/0001-fargate-not-ec2.md), [ADR-0003](../adr/0003-service-connect.md)).
- CI **builds, scans, pushes**, and **deploys** via GitHub Actions OIDC ([ADR-0002](../adr/0002-ci-deploys-unlike-eks-gitops.md)).
- Frontend uses **native blue/green**; other services roll ([ADR-0004](../adr/0004-blue-green-native-vs-codedeploy.md)).
- After proof screenshots, **teardown** stops AWS cost.

## Done means

1. HTTPS storefront 200 on ALB for the core path (frontend + productcatalog + cart + checkout + redis-cart).
2. Service Connect discovery working; add-to-cart / checkout happy path.
3. Green build-scan-push + OIDC deploy with a new task definition revision.
4. Blue/green proof on frontend + rollback runbook.
5. CloudWatch baseline (logs, Insights, 3–5 alarms) with proof.
6. Ordered destroy; README shows **reference (torn down)**.

Proof checklist: [proof-screenshots-checklist.md](../proof-screenshots-checklist.md).

## Progress tracker

| Phase | Status | Notes |
|------:|--------|-------|
| 1 — Repo foundation | ⬜ | |
| 2 — Terraform foundation | ⬜ | |
| 3 — Edge TLS | ⬜ | |
| 4 — Secrets + Boutique core | ⬜ | |
| 5 — CI build + deploy | ⬜ | |
| 6 — Blue/green | ⬜ | |
| 7 — Observability | ⬜ | |
| 8 — Hardening | ⬜ | |
| 9 — Readiness + proof | ⬜ | |
| 10 — Teardown | ⬜ | |

## Setup topic catalog

Frozen by **Setup Phase A** (see [`setup/README.md`](setup/README.md)). Refine only with explicit approval + catalog update.

| ID | Topic file | Intent |
|----|------------|--------|
| 01 | `01-prerequisites.md` | Tools, AWS account, GitHub repo, CLI checks |
| 02 | `02-repo-foundation.md` | Skeleton dirs, Makefile, ignore, pre-commit, LICENSE |
| 03 | `03-remote-state.md` | S3 + `use_lockfile`; `backend.hcl.example` |
| 04 | `04-network-ecs-ecr-iam.md` | VPC, ECS cluster, ECR, GitHub OIDC roles |
| 05 | `05-alb-dns-tls.md` | ALB, ACM, DNS hostname, HTTPS listener |
| 06 | `06-secrets.md` | Secrets Manager / SSM; task secret refs |
| 07 | `07-boutique-core-services.md` | Core services + Service Connect + scaling stubs |
| 08 | `08-ci-build-scan-push.md` | GHA build → Trivy → ECR digest/tag |
| 09 | `09-ci-deploy.md` | OIDC deploy; rolling service update; revision wait |
| 10 | `10-blue-green.md` | Frontend native blue/green + rollback |
| 11 | `11-observability.md` | Log groups, Container Insights, alarms, dashboard |
| 12 | `12-hardening.md` | Checkov gate, SG/IAM review, retention, Spot notes |
| 13 | `13-readiness-proof.md` | Proof set P02–P07 (+ optionals); README proof section |
| 14 | `14-teardown.md` | Destroy workflow; mark reference (torn down); P08 |

## Phase map → setup topics

| Phase | What it delivers | Size | Setup topics | Key ADRs |
|------:|------------------|------|--------------|----------|
| 1 | Repo spine + prerequisites | S | 01 · 02 | — |
| 2 | Remote state + VPC/ECS/ECR/OIDC | L | 03 · 04 | 0001 · 0002 |
| 3 | ALB + ACM + DNS | M | 05 | — |
| 4 | Secrets + Boutique core on Service Connect | XL | 06 · 07 | 0003 |
| 5 | Build-scan-push + OIDC rolling deploy | L | 08 · 09 | 0002 |
| 6 | Frontend native blue/green | M | 10 | 0004 |
| 7 | CloudWatch baseline | M | 11 | — |
| 8 | Hardening + cost controls | M | 12 | — |
| 9 | Readiness + proof pack | M | 13 | — |
| 10 | Teardown | S | 14 | — |

Phases **1–10** are the closed reference path. Optional Phase 2b (full 11 Boutique services), cosign, ElastiCache, ADOT/X-Ray stay out of the frozen 01–14 catalog unless you expand Setup A on purpose.

---

## Phase detail

### Phase 1 — Repo foundation

| | |
|--|--|
| **Objectives** | Series-shaped repo skeleton; local/CI hygiene; prereq checklist |
| **Complexity** | S · ~1 session |
| **Tasks** | Create Layout dirs (`terraform/`, `services/`, `docs/guides/setup/`, …); root `Makefile`, `.gitignore`, pre-commit/gitleaks/yamllint as siblings; document tool versions as `TBD (look up)` in topic 01 |
| **Outputs** | Empty-but-documented tree; topic 01–02 bodies (authored in Setup B) |
| **Validation** | `make` help or fmt target exists; clone path matches context |
| **Risks / rollback** | Over-creating non-series files — delete extras; follow boutique-series-layout rule |
| **Setup topics** | 01, 02 |
| **Approval gate** | Skeleton matches Layout; no mass app code |

### Phase 2 — Terraform foundation

| | |
|--|--|
| **Objectives** | Remote state; VPC (2 AZ); ECS cluster Fargate; ECR; GitHub OIDC IAM |
| **Complexity** | L · ~2–3 sessions |
| **Tasks** | Modules under `terraform/modules/{vpc,ecr,ecs_cluster,iam_github_oidc}`; `terraform/envs/ref`; backend example; apply foundation only |
| **Outputs** | Cluster ARN; ECR repos; OIDC provider + roles (deploy/destroy split preferred) |
| **Validation** | `terraform plan/apply` clean; ECS cluster visible in `eu-central-1`; OIDC trust shows repo/branch |
| **Risks / rollback** | State lock / partial apply — `terraform destroy` targeted; keep modules small |
| **Setup topics** | 03, 04 |
| **Approval gate** | Foundation up; no Boutique tasks yet (or only optional hello) |

### Phase 3 — Edge TLS

| | |
|--|--|
| **Objectives** | Public HTTPS via ALB + ACM (+ DNS) |
| **Complexity** | M · ~1–2 sessions |
| **Tasks** | `terraform/modules/alb`; certificate validation; HTTP→HTTPS redirect; placeholder or hello target until Phase 4 |
| **Outputs** | HTTPS listener; hostname decided (was open question) |
| **Validation** | Browser or `curl -I https://…` → 200/302 as designed; **O04** ACM Issued optional |
| **Risks / rollback** | DNS/ACM pending forever — use DNS validation runbook; destroy ALB if pausing |
| **Setup topics** | 05 |
| **Approval gate** | TLS path works (**P02** when storefront exists; hello 200 acceptable interim) |

### Phase 4 — Secrets + Boutique core

| | |
|--|--|
| **Objectives** | Secrets injection; core five + redis-cart on Service Connect; scaling stubs |
| **Complexity** | XL · ~2–3 sessions |
| **Tasks** | `terraform/modules/{ecs_service,secrets}`; `services/{frontend,productcatalog,cart,checkout,redis-cart}` + `services/images.yaml` pins; Service Connect namespace |
| **Outputs** | Running core path; cart/checkout happy path |
| **Validation** | Services RUNNING; SC bindings; **P03**, **P04**; **O03** task roles optional |
| **Risks / rollback** | Image incompat on Fargate — pin known-good digests; roll service to previous revision |
| **Setup topics** | 06, 07 |
| **Approval gate** | Happy path works before CI automation is mandatory |

### Phase 5 — CI build + deploy

| | |
|--|--|
| **Objectives** | GHA build-scan-push + OIDC rolling deploy |
| **Complexity** | L · ~2 sessions |
| **Tasks** | `.github/workflows/ci-terraform.yml`, `build-scan-push.yml`, `deploy.yml`; Trivy fail on critical; digest/immutable tag; register revision + update-service |
| **Outputs** | Green pipelines; new task definition revision |
| **Validation** | **P05**, **P06**; **O02** scan gate optional |
| **Risks / rollback** | Over-broad deploy role — tighten IAM; revert workflow; previous revision |
| **Setup topics** | 08, 09 |
| **Approval gate** | One successful OIDC deploy on `ref` |

### Phase 6 — Blue/green

| | |
|--|--|
| **Objectives** | Frontend native blue/green + rollback runbook |
| **Complexity** | M · ~1–2 sessions |
| **Tasks** | Deployment controller / traffic shift for frontend; document failure → rollback; capture **P07** |
| **Outputs** | Runbook section; proof shot |
| **Validation** | Blue/green completes or controlled rollback demonstrated |
| **Risks / rollback** | Stuck deployment — AWS console/CLI rollback to prior revision |
| **Setup topics** | 10 |
| **Approval gate** | FR-05 satisfied |

### Phase 7 — Observability

| | |
|--|--|
| **Objectives** | Logs, Container Insights, 3–5 alarms, simple dashboard |
| **Complexity** | M · ~1 session |
| **Tasks** | Log groups; Insights; alarms (5xx, unhealthy, CPU/mem, ALB latency); optional ADOT later (out of 01–14) |
| **Outputs** | Alarm test proof (**O01** optional) |
| **Validation** | Metrics visible; at least one alarm test ALARM→OK preferred |
| **Risks / rollback** | Log cost — retention 7d; disable noisy alarms |
| **Setup topics** | 11 |
| **Approval gate** | FR-07 baseline met |

### Phase 8 — Hardening

| | |
|--|--|
| **Objectives** | Checkov/tfsec in CI; SG/IAM review; cost controls documented |
| **Complexity** | M · ~1 session |
| **Tasks** | Policy gates; review ALB→frontend SG; execution≠task role; Spot/retention notes in `docs/security.md` (authored later) |
| **Outputs** | Hardening notes; optional **O02**/**O03** shots |
| **Validation** | CI policy gate green (or documented exceptions) |
| **Risks / rollback** | False positives — waive with reason in security doc |
| **Setup topics** | 12 |
| **Approval gate** | Security baseline checklist signed off |

### Phase 9 — Readiness + proof

| | |
|--|--|
| **Objectives** | Complete core proof set; README proof section |
| **Complexity** | M · ~1 session |
| **Tasks** | Fill P02–P07 gaps; wire README proof like siblings; readiness checklist |
| **Outputs** | Proof images under `assets/images/`; README links |
| **Validation** | Minimum proof set complete per checklist |
| **Risks / rollback** | Missing shots — recapture before destroy |
| **Setup topics** | 13 |
| **Approval gate** | Ready for teardown |

### Phase 10 — Teardown

| | |
|--|--|
| **Objectives** | Destroy `ref`; mark **reference (torn down)** |
| **Complexity** | S · ~1 session |
| **Tasks** | `destroy.yml` manual dispatch; runbook; README badge/status; **P08** |
| **Outputs** | Empty billables; historical proof only |
| **Validation** | No orphan ALB/NAT/ECS/ECR cost drivers (confirm in console) |
| **Risks / rollback** | State drift — import or manual delete with runbook order |
| **Setup topics** | 14 |
| **Approval gate** | FR-08 done; reference closed |

---

## Milestones (after Setup Phase D READY)

A milestone is one coherent capability after **all** of its setup topics are done. Feature FC reviews (testing → security → code → docs) run **only after** Phase D **READY** — not mid bootstrap.

| Milestone | After setup topics | Signal |
|-----------|--------------------|--------|
| M1 Foundation reachable | 01–05 | Cluster + HTTPS edge path |
| M2 Core Boutique path | 06–07 | Checkout happy path on Service Connect |
| M3 CI deploy path | 08–09 | Green OIDC deploy + new revision |
| M4 Progressive delivery | 10 | Blue/green proof |
| M5 Operable reference | 11–13 | Alarms + proof pack |
| M6 Clean teardown | 14 | Destroyed; README torn down |

FC review chain per milestone (post-READY): `fc-implementation` (if feature work) → `fc-testing` → `fc-security` → `fc-code-review` → `fc-documentation-review`.

---

## Cross-reference map

| Phase | Milestone | Setup topics | Repo paths | FR IDs |
|------:|-----------|--------------|------------|--------|
| 1 | (prep) | 01–02 | repo root, `docs/`, `scripts/` | — |
| 2 | M1 | 03–04 | `terraform/modules/*`, `terraform/envs/ref` | — |
| 3 | M1 | 05 | `terraform/modules/alb` | FR-01 (edge) |
| 4 | M2 | 06–07 | `services/`, `terraform/modules/ecs_service`, `secrets` | FR-01, FR-02, FR-06 |
| 5 | M3 | 08–09 | `.github/workflows/`, `services/images.yaml` | FR-03, FR-04 |
| 6 | M4 | 10 | frontend service / workflows | FR-05 |
| 7 | M5 | 11 | Terraform alarms / CW | FR-07 |
| 8 | M5 | 12 | CI policy, `docs/security.md` | NFR Security |
| 9 | M5 | 13 | `assets/images/`, README | FR-01…07 proof |
| 10 | M6 | 14 | destroy workflow, runbooks | FR-08 |

---

## Required Files Inventory

Setup Phase A **reuses** this list. Deltas need explicit approval.

| Order | Path | Tag | Owner topic | Minimum content |
|------:|------|-----|-------------|-----------------|
| 1 | `Makefile` | SETUP_REQUIRED | 02 | fmt/validate/help targets |
| 2 | `.gitignore` | SETUP_REQUIRED | 02 | TF, secrets, OS junk |
| 3 | `.pre-commit-config.yaml` | SETUP_REQUIRED | 02 | Basic hooks (align siblings) |
| 4 | `.gitleaks.toml` / `.yamllint.yml` | SETUP_REQUIRED | 02 | As on AKS/EKS siblings |
| 5 | `LICENSE` | SETUP_REQUIRED | 02 | Same family as siblings |
| 6 | `terraform/backend.hcl.example` | SETUP_REQUIRED | 03 | Bucket/table/region placeholders |
| 7 | `terraform/modules/vpc/*` | SETUP_REQUIRED | 04 | Multi-AZ public/private + NAT option |
| 8 | `terraform/modules/ecr/*` | SETUP_REQUIRED | 04 | Repos + scan-on-push |
| 9 | `terraform/modules/ecs_cluster/*` | SETUP_REQUIRED | 04 | Fargate cluster / capacity providers |
| 10 | `terraform/modules/iam_github_oidc/*` | SETUP_REQUIRED | 04 | OIDC provider + deploy/destroy roles |
| 11 | `terraform/envs/ref/*.tf` | SETUP_REQUIRED | 04 | Wire modules; `eu-central-1` |
| 12 | `terraform/modules/alb/*` | SETUP_REQUIRED | 05 | HTTPS listener, redirect, TG |
| 13 | `terraform/modules/secrets/*` | SETUP_REQUIRED | 06 | Secret resources + IAM for tasks |
| 14 | `terraform/modules/ecs_service/*` | SETUP_REQUIRED | 07 | Task def, service, SC, scaling stubs |
| 15 | `services/images.yaml` | SETUP_REQUIRED | 07 | Digest / immutable tag pins |
| 16 | `services/frontend/**` | SETUP_REQUIRED | 07 | Task/service inputs |
| 17 | `services/productcatalog/**` | SETUP_REQUIRED | 07 | Task/service inputs |
| 18 | `services/cart/**` | SETUP_REQUIRED | 07 | Task/service inputs |
| 19 | `services/checkout/**` | SETUP_REQUIRED | 07 | Task/service inputs |
| 20 | `services/redis-cart/**` | SETUP_REQUIRED | 07 | Task/service inputs |
| 21 | `services/README.md` | SETUP_REQUIRED | 07 | Purpose / pin rules |
| 22 | `.github/workflows/ci-terraform.yml` | SETUP_REQUIRED | 08 | fmt, validate, Checkov/tfsec |
| 23 | `.github/workflows/build-scan-push.yml` | SETUP_REQUIRED | 08 | Build/retag, Trivy, ECR push |
| 24 | `.github/workflows/deploy.yml` | SETUP_REQUIRED | 09 | OIDC deploy rolling (+ hooks for BG) |
| 25 | `.github/workflows/destroy.yml` | SETUP_REQUIRED | 14 | Manual destroy |
| 26 | `docs/guides/setup/README.md` | SETUP_REQUIRED | A/01 | Catalog index |
| 27 | `docs/guides/setup/01-…` … `14-…` | SETUP_REQUIRED | B | One guide per topic |
| 28 | `docs/runbooks/teardown.md` | SETUP_REQUIRED | 14 | Ordered destroy |
| 29 | `docs/runbooks/rollback-blue-green.md` | SETUP_REQUIRED | 10 | Rollback steps |
| 30 | `assets/images/` proof PNGs | SETUP_REQUIRED | 13 | P01–P08 (+ optionals) |
| 31 | `tests/` validate wrappers | FEATURE_REQUIRED | 12 | TF/policy checks |
| 32 | `examples/` | FEATURE_REQUIRED | 02+ | Minimal samples only |
| 33 | Extra `services/*` (Phase 2b) | FEATURE_REQUIRED | — | Only if scope expands |

---

## Scope reminder

**In:** one account, one region (`eu-central-1`), one `ref` env, ECS Fargate, Service Connect, GHA OIDC deploy, short paid window then teardown.

**Out:** Kubernetes/GitOps, EC2 launch type, RDS, multi-region, always-on demo, full 11 services unless explicitly added to Setup A.

Open questions still blocking some topic bodies: hostname/ACM, € ceiling, cosign, NAT vs endpoints, exact GitHub URL — resolve in Setup A/B or Architecture follow-ups; do not invent pins.

## How to read this repo (after docs exist)

1. Skim README → [architecture](../architecture.md) → ADRs.
2. Rebuild with [setup](setup/README.md); deploy with [deployment](deployment.md).
3. Use this page for the **phase story** and inventory behind that order.

## Pack order reminder

**Next gates before Setup Phase A:** Documentation standards → Project README → then Setup A (freeze catalog). Do not start Setup A until those gates are Approved.

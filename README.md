# boutique-ecs-fargate

[![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.9-purple.svg)](https://www.terraform.io/)
[![ECS](https://img.shields.io/badge/ECS-Fargate-FF9900.svg)](https://aws.amazon.com/ecs/)
[![GitHub Actions](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF.svg)](https://docs.github.com/actions)
[![Service Connect](https://img.shields.io/badge/discovery-Service%20Connect-232F3E.svg)](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/service-connect.html)
[![Maturity](https://img.shields.io/badge/maturity-reference%20(torn%20down)-lightgrey.svg)](docs/architecture.md)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)

## What this is

This repository is a platform engineering **reference** for running [Online Boutique](https://github.com/GoogleCloudPlatform/microservices-demo) on **Amazon ECS Fargate**. It shows an AWS-native path: Terraform for the foundation, ECR for images, Service Connect for discovery, and GitHub Actions with OIDC for build, scan, and **deploy**.

On Kubernetes you can keep Git as the only apply authority (see [boutique-eks-gitops](https://github.com/btilki/boutique-eks-gitops), where **CI never deploys**). ECS usually works the other way: push an image, register a task definition revision, update the service. This project follows that model on purpose and documents the contrast in [ADR-0002](docs/adr/0002-ci-deploys-unlike-eks-gitops.md).

Hard rules: **no Kubernetes**, Fargate only ([ADR-0001](docs/adr/0001-fargate-not-ec2.md)), Service Connect for east-west traffic ([ADR-0003](docs/adr/0003-service-connect.md)), rolling updates by default with **native blue/green** on frontend ([ADR-0004](docs/adr/0004-blue-green-native-vs-codedeploy.md)).

Target maturity: **reference (lived, then torn down)** — short live window, proof screenshots, then destroy. Rebuild path: [`docs/guides/setup/`](docs/guides/setup/) (topics 01–14).

## Where to start

| I want to… | Read |
|------------|------|
| Understand the project in ~10 minutes | This README → [architecture](docs/architecture.md) → [ADR-0002](docs/adr/0002-ci-deploys-unlike-eks-gitops.md) → [Proof](#proof) |
| Review design and controls | [architecture](docs/architecture.md) · [security](docs/security.md) · [deployment](docs/guides/deployment.md) · [ADRs](docs/adr/) |
| Rebuild or operate | [getting-started](docs/guides/getting-started.md) · [setup](docs/guides/setup/) · [runbooks](docs/runbooks/) |

Pillars and guides: [architecture](docs/architecture.md) · [security](docs/security.md) · [operations](docs/operations.md) · [getting-started](docs/guides/getting-started.md) · [deployment](docs/guides/deployment.md) · [implementation plan](docs/guides/implementation-plan.md) · [setup/](docs/guides/setup/) · [runbooks/](docs/runbooks/README.md) · [adr/](docs/adr/README.md) · [docs index](docs/README.md).

## Repo map

```text
boutique-ecs-fargate/
├── terraform/          # VPC, ECS, ECR, ALB, OIDC, secrets modules + envs/ref
├── services/           # Boutique image pins + task/service inputs (not Helm/GitOps)
├── docs/               # Pillars, guides, setup 01–14, runbooks, ADRs
├── assets/images/      # Architecture + proof screenshots
├── .github/workflows/  # terraform CI, build-scan-push, deploy, destroy
├── scripts/            # Small helpers (no bypass of setup)
├── tests/              # Validate / policy wrappers
└── examples/           # Minimal samples
```

## Architecture at a glance

Single AWS account and region (`eu-central-1`), one environment named `ref`. Users hit an ALB with ACM. Frontend runs on Fargate in private subnets; productcatalog, cart, checkout, and redis-cart use **Service Connect**. GitHub Actions assumes AWS roles over OIDC to push to ECR and to deploy new task definition revisions.

More detail: [architecture](docs/architecture.md).

![Architecture overview — ALB, ECS Fargate, Service Connect, ECR, OIDC](assets/images/architecture-overview.png)

```mermaid
flowchart LR
  Users((Users)) -->|HTTPS ACM+ALB| FE[frontend]
  FE --> SC[Service Connect]
  SC --> Core[catalog / cart / checkout / redis-cart]
  GHA[GitHub Actions] -->|OIDC push| ECR[ECR]
  GHA -->|OIDC deploy| ECS[ECS services]
```

## Features

| Capability | Status |
|------------|--------|
| Architecture + ADRs (Fargate, CI deploy, Service Connect, blue/green) | ✅ |
| Architecture proof diagram (P01) | ✅ |
| Terraform modules + `envs/ref` | ✅ |
| Boutique core on Fargate + Service Connect (11 services) | ✅ |
| GHA build-scan-push + OIDC deploy | ✅ |
| Frontend native blue/green | ✅ |
| CloudWatch baseline | ✅ |
| Setup topics 01–14 | ✅ authored; live `ref` through topic 13 |
| Live storefront / pipeline proof shots | ✅ P01–P08 + O01–O04 |
| Maturity badge **reference (torn down)** | ✅ after topic 14 destroy |

## Proof

Screenshots from the live `ref` window ([setup topic 13](docs/guides/setup/13-readiness-proof.md)). Prefer picks **P01, P02, P03, P05, P07** (+ **P04**). Full list: [`docs/proof-screenshots-checklist.md`](docs/proof-screenshots-checklist.md). After topic 14 teardown these images stay as historical evidence, not a live demo.

**Architecture (P01)** — ALB → Fargate → Service Connect → ECR / Secrets / CloudWatch:

![Architecture overview — ALB, ECS Fargate, Service Connect, ECR, OIDC](assets/images/architecture-overview.png)

**HTTPS storefront (P02)** — `https://boutique-ecs.biroltilki.art` returns 200:

![HTTPS storefront](assets/images/proof-02-https-storefront.png)

**Service Connect (P03)** — core ECS services + discovery:

![ECS services and Service Connect](assets/images/proof-03-ecs-service-connect.png)

**OIDC deploy (P05)** — green Actions deploy + new task definition revision:

![OIDC deploy and task definition revision](assets/images/proof-05-deploy-revision.png)

**Blue/green (P07)** — frontend native progressive delivery (`:5` / `:6` + dual target groups):

![Frontend blue/green dual target groups](assets/images/proof-07-blue-green.png)

**Checkout (P04)** — add-to-cart / checkout happy path:

![Storefront checkout happy path](assets/images/proof-04-checkout.png)

Remaining crops (P06, O01–O04, **P08**) live under `assets/images/` (including `proof-08-torn-down.png`).

## Scope and limits

- One account, one region, one `ref` environment — not multi-region HA, not an always-on demo.
- Eleven Boutique services run in `ref` (core path plus currency, recommendation, shipping, ad, payment, email).
- No Kubernetes, no Argo CD, no Kyverno. CI **does** deploy here; that is intentional vs the EKS GitOps sibling.
- Storefront: `https://boutique-ecs.biroltilki.art` (Namecheap DNS). Monthly cost ceiling, cosign, and NAT vs VPC endpoints remain open decisions.

Rebuild through [`docs/guides/setup/`](docs/guides/setup/) (topics 01–14). Do not treat this README as a bootstrap script.

## Tech stack

| Area | Tools used in this repo |
|------|-------------------------|
| Cloud | AWS `eu-central-1` · Terraform ≥ 1.9 · ECS Fargate |
| Delivery | GitHub Actions · OIDC · ECR · Trivy · rolling + native blue/green |
| Discovery / edge | Service Connect · Cloud Map · ALB · ACM |
| Secrets / policy | Secrets Manager / SSM · IAM roles · Checkov/tfsec in CI |
| Observability | CloudWatch Logs · Container Insights · alarms |

Security notes: [security](docs/security.md). Day-2: [operations](docs/operations.md).

## Prerequisites

- AWS account with rights for VPC, ECS, ECR, ALB, ACM, IAM OIDC
- Terraform ≥ 1.9, AWS CLI, Docker (versions in setup topic 01)
- GitHub repository for Actions
- Local checks: `make test` (and `make checkov` when Checkov is installed) — see [`tests/README.md`](tests/README.md)

Start at setup topic **01**: [`docs/guides/setup/`](docs/guides/setup/).

## Quick start

1. Read [getting-started](docs/guides/getting-started.md).
2. Follow ordered topics under [`docs/guides/setup/`](docs/guides/setup/) (01 → 14).
3. Deploy / release: [deployment](docs/guides/deployment.md) · [release](docs/guides/release.md).
4. Tear down with the destroy workflow / teardown runbook when proof is done.

Do not `terraform apply` from this README alone.

## Docs map

| Doc | Job |
|-----|-----|
| [docs/README.md](docs/README.md) | Documentation catalog |
| [architecture](docs/architecture.md) | System map |
| [implementation plan](docs/guides/implementation-plan.md) | Phases + inventory |
| [traceability](docs/traceability.md) | FR/NFR → artifacts |
| [setup/](docs/guides/setup/) | Rebuild ledger |
| [operations](docs/operations.md) · [runbooks/](docs/runbooks/) | Day-2 |
| [release](docs/guides/release.md) | Tag → validate → promote → rollback |

## License · Related

Apache 2.0 — see [`LICENSE`](LICENSE) (added with repo foundation).

Sister Boutique references:

- [boutique-eks-gitops](https://github.com/btilki/boutique-eks-gitops) — EKS · GitOps · CI never deploys
- [boutique-aks-devsecops](https://github.com/btilki/boutique-aks-devsecops) — AKS · DevSecOps
- [boutique-gke-sre](https://github.com/btilki/boutique-gke-sre) — GKE · SRE

# boutique-ecs-fargate

[![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.9-purple.svg)](https://www.terraform.io/)
[![ECS](https://img.shields.io/badge/ECS-Fargate-FF9900.svg)](https://aws.amazon.com/ecs/)
[![GitHub Actions](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF.svg)](https://docs.github.com/actions)
[![Service Connect](https://img.shields.io/badge/discovery-Service%20Connect-232F3E.svg)](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/service-connect.html)
[![Maturity](https://img.shields.io/badge/maturity-reference%20(torn%20down)-blue.svg)](docs/architecture.md)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)

## What this is

This repository is a platform engineering reference for running [Online Boutique](https://github.com/GoogleCloudPlatform/microservices-demo) on **Amazon ECS Fargate**. It brings together Terraform for the AWS foundation, ECR for images, Service Connect for discovery, CloudWatch for ops signals, and GitHub Actions with OIDC for build, scan, and **deploy**.

On Kubernetes you can keep Git as the only apply authority (see [boutique-eks-gitops](https://github.com/btilki/boutique-eks-gitops), where **CI never deploys**). ECS usually works the other way: push an image, register a task definition revision, update the service. When teams bolt a GitOps control plane onto that path without changing the platform, they end up with two sources of truth—the pipeline and the cluster API. This project follows the ECS-native model on purpose: **CI does deploy** via short-lived OIDC roles. The contrast is documented in [ADR-0002](docs/adr/0002-ci-deploys-unlike-eks-gitops.md).

Hard rules: **no Kubernetes**, Fargate only ([ADR-0001](docs/adr/0001-fargate-not-ec2.md)), Service Connect for east-west traffic ([ADR-0003](docs/adr/0003-service-connect.md)), rolling updates by default with **native blue/green** on frontend ([ADR-0004](docs/adr/0004-blue-green-native-vs-codedeploy.md)).

This is a **closed reference architecture** built with production-oriented ECS patterns. The path was implemented and tested, then the paid AWS resources were removed, so there is no live storefront to open today. Maturity: **reference (torn down)**.

## Where to start

| I want to… | Read |
|------------|------|
| Understand the project in ~10 minutes | This README → [security](docs/security.md) → [Proof](#proof) → [ADR-0002](docs/adr/0002-ci-deploys-unlike-eks-gitops.md) |
| Review design and controls | [architecture](docs/architecture.md) · [security](docs/security.md) · [deployment](docs/guides/deployment.md) · [ADRs](docs/adr/) |
| Confirm pins and workflows | [pin matrix](docs/architecture.md#pin-matrix) · [`.github/workflows/`](.github/workflows/) · then [setup 01](docs/guides/setup/01-prerequisites.md) |
| Rebuild or operate | [getting-started](docs/guides/getting-started.md) · [setup 01–14](docs/guides/setup/README.md) · [runbooks](docs/runbooks/) |

Skim = what and why. Design review = decisions and limits. Rebuild = ordered setup.

Pillars and guides: [architecture](docs/architecture.md) ([pin matrix](docs/architecture.md#pin-matrix)) · [security](docs/security.md) · [operations](docs/operations.md) · [getting-started](docs/guides/getting-started.md) · [deployment](docs/guides/deployment.md) · [implementation plan](docs/guides/implementation-plan.md) · [setup/](docs/guides/setup/README.md) · [runbooks/](docs/runbooks/README.md) · [adr/](docs/adr/README.md).

## Repo map

![Boutique ECS Fargate Platform — Repository Map and Navigation](assets/images/boutique-ecs-fargate-platform-map.png)

```text
boutique-ecs-fargate/
├── terraform/          # VPC, ECS, ECR, ALB, OIDC, secrets + envs/ref
├── services/           # Boutique image pins + task/service inputs
├── docs/               # Pillars, guides, setup 01–14, runbooks, ADRs
├── assets/images/      # Platform map + proof screenshots
├── .github/workflows/  # terraform CI, build-scan-push, deploy, destroy
├── scripts/            # Local helpers (e.g. tf-validate)
├── tests/              # Validate / policy wrappers
└── examples/           # Minimal samples
```

## Architecture at a glance

Single AWS account and region (`eu-central-1`), one environment named `ref`. Users hit an ALB with ACM. Eleven Boutique services ran on Fargate in private subnets with **Service Connect** for discovery. GitHub Actions assumes AWS roles over OIDC to push to ECR and to deploy new task definition revisions. Frontend uses native **blue/green**; other services roll by default.

More detail: [architecture](docs/architecture.md). Main contrast with GitOps: [ADR-0002](docs/adr/0002-ci-deploys-unlike-eks-gitops.md).

```mermaid
flowchart LR
  Users((Users)) -->|HTTPS ACM+ALB| FE[frontend]
  FE --> SC[Service Connect]
  SC --> Core[backends + redis-cart]
  GHA[GitHub Actions] -->|OIDC push| ECR[ECR]
  GHA -->|OIDC deploy| ECS[ECS services]
```

## Proof

Screenshots from the live `ref` window (2026-12). The stack was deleted afterward, so these images are historical evidence rather than a live demo. Remaining crops live under `assets/images/` (capture notes: [setup topic 13](docs/guides/setup/13-readiness-proof.md)).

**HTTPS storefront** — `https://boutique-ecs.biroltilki.art` over ACM TLS:

![HTTPS storefront](assets/images/proof-02-https-storefront.png)

**OIDC deploy** — green Actions deploy and a new task definition revision:

![OIDC deploy and task definition revision](assets/images/proof-05-deploy-revision.png)

**Blue/green** — frontend native progressive delivery (dual target groups):

![Frontend blue/green dual target groups](assets/images/proof-07-blue-green.png)

## Scope and limits

This is a single AWS account and single-region demonstration—not multi-region high availability, and not a service that stays online. One environment (`ref`) held all eleven Boutique services for the live window.

CI **does** deploy here; that is intentional vs the EKS GitOps sibling. There is no Argo CD, Kyverno, or Helm delivery path in this tree.

Monthly € ceiling, cosign sign/attest, and NAT vs VPC endpoints remain open decisions—do not invent them from this README. Cosign and deeper supply-chain attest stay optional; see [security](docs/security.md#what-is-intentionally-not-claimed).

To build again, follow [setup 01–14](docs/guides/setup/README.md). This repository does not claim a formal security disclosure process.

## Tech stack

| Area | Tools used in this repo |
|------|-------------------------|
| Cloud | AWS `eu-central-1` · Terraform ≥ 1.9 · ECS Fargate |
| Delivery | GitHub Actions · OIDC · ECR · Trivy · rolling + native blue/green |
| Discovery / edge | Service Connect · Cloud Map · ALB · ACM |
| Secrets / policy | Secrets Manager / SSM · IAM roles · Checkov in CI |
| Observability | CloudWatch Logs · Container Insights · alarms · dashboard |

Security notes: [security](docs/security.md). Day-2 ops and runbooks: [operations](docs/operations.md).

## License

Apache 2.0 — see [`LICENSE`](LICENSE).

Sister Boutique references (same series, different delivery column): [boutique-eks-gitops](https://github.com/btilki/boutique-eks-gitops) · [boutique-aks-devsecops](https://github.com/btilki/boutique-aks-devsecops) · [boutique-gke-sre](https://github.com/btilki/boutique-gke-sre).

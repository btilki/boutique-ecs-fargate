# boutique-ecs-fargate

AWS-native **ECS Fargate** platform reference for Google Online Boutique: Terraform, Service Connect, ALB, ECR, GitHub Actions OIDC, Trivy, rolling + blue/green, CloudWatch.

This repo completes the Boutique multi-cloud series (GKE SRE / AKS DevSecOps / EKS GitOps) with the missing **ECS** column. **No Kubernetes.**

> Status: scaffold + prompt pack. Infrastructure and live proof are not applied yet.

## Where to start

1. Open this folder in Cursor (`File → Open Folder`).
2. Read [AGENTS.md](AGENTS.md) and [prompts/USAGE-GUIDE.md](prompts/USAGE-GUIDE.md).
3. Turkish walkthrough: [docs/prompt-kullanim-rehberi.md](docs/prompt-kullanim-rehberi.md).
4. Start the pack with `prompts/pi/pi-master-prompt.md`, then confirm `prompts/project-context.md`.
5. Capture proof with [docs/ekran-goruntusu-kontrol-listesi.md](docs/ekran-goruntusu-kontrol-listesi.md) before any teardown.

Proposal (design thesis): [docs/ecs-proje-onerisi.md](docs/ecs-proje-onerisi.md).

## Thesis (hard rules)

- Compute: **ECS Fargate** only (no EC2 launch type).
- Discovery: **Service Connect**.
- CI: **GitHub Actions + OIDC** — CI **does** deploy (conscious contrast with boutique-eks-gitops).
- Default deploy: rolling; selected service(s): blue/green.
- Short live window → screenshots → `terraform destroy`.

## Phases (proposal roadmap)

| Phase | Outcome |
|-------|---------|
| 0 — Decisions | ADRs, cost ceiling, teardown rule |
| 1 — Skeleton | VPC, ALB, ECS cluster, OIDC, ECR, hello service |
| 2 — Boutique core | frontend + productcatalog + cart + checkout + redis-cart + Service Connect |
| 3 — CI/CD | build-scan-push + deploy OIDC |
| 4 — Blue/green | frontend (or one SC service) + rollback proof |
| 5 — Observability | Container Insights, alarms, dashboard |
| 6 — Harden | Checkov, SG review, Spot/log retention, cost note |
| 7 — Close | Proof set, teardown, “reference (torn down)” |

## Folder map

```text
boutique-ecs-fargate/
├── AGENTS.md                 # Cursor standing context for this folder
├── README.md
├── docs/
│   ├── ecs-proje-onerisi.md
│   ├── prompt-kullanim-rehberi.md
│   └── ekran-goruntusu-kontrol-listesi.md
├── prompts/                  # Adapted DevOps prompt pack (PI → FC → PF)
│   ├── README.md
│   ├── USAGE-GUIDE.md
│   ├── ADAPTATIONS.md
│   ├── project-context.md
│   ├── status-ledger.md
│   ├── pi/  fc/  pf/
├── screenshots/              # Proof images (fill before teardown)
└── (terraform/, .github/, … appear via PI Structure + Setup)
```

## Tech stack (target)

| Layer | Choice |
|-------|--------|
| Cloud | AWS `eu-central-1` |
| Compute | ECS Fargate |
| IaC | Terraform |
| CI | GitHub Actions + OIDC |
| Registry | ECR |
| Edge | ALB + ACM |
| Observability | CloudWatch |

No secrets or account IDs belong in this repository.

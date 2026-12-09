# Architecture

## Context and goals

This repository is a **reference** for running [Online Boutique](https://github.com/GoogleCloudPlatform/microservices-demo) on **Amazon ECS Fargate** in `eu-central-1`.

Hard rules for this reference:

- **No Kubernetes.** No EKS, Argo CD, Helm GitOps, or Kyverno.
- **AWS-native delivery.** Git and CI produce images and task definition revisions; ECS services are updated through the AWS API (rolling by default; selected blue/green).
- **CI does deploy** via GitHub Actions OIDC — the deliberate opposite of [boutique-eks-gitops](https://github.com/btilki/boutique-eks-gitops), where CI never deploys ([ADR-0002](adr/0002-ci-deploys-unlike-eks-gitops.md)).

Maturity: **reference (lived, then torn down)**. Proof screenshots and ADRs remain after destroy.

## Pin matrix

Confirm these pins when reviewing or rebuilding. Exact digests live in `services/images.yaml` and env tfvars after a live push.

| Pin | Value / location |
|-----|------------------|
| Terraform | `>= 1.9` — `terraform/envs/ref/versions.tf` |
| Region / env | `eu-central-1` · `terraform/envs/ref` |
| Upstream Boutique | `v0.10.5` (retags / digests in ECR) — `services/images.yaml` · build-scan-push |
| Image truth | Digest or immutable tag — never `:latest` as pin |
| CI | GitHub Actions — `.github/workflows/ci-terraform.yml`, `build-scan-push.yml`, `deploy.yml`, `destroy.yml` |
| Storefront host | `boutique-ecs.biroltilki.art` (Namecheap Path B + ACM) |
| Frontend delivery | Native `BLUE_GREEN` — [ADR-0004](adr/0004-blue-green-native-vs-codedeploy.md) |
| Autoscaling | CPU 70%, min 1 / max 2 — `terraform/modules/ecs_service` |

## Functional requirements

Setup guides cite **FR-xx** IDs for traceability. ADRs remain the authoritative decisions; this table maps requirements to topics.

| ID | Requirement | Setup topic | Related |
|----|-------------|-------------|---------|
| FR-01 | Core Boutique path on Fargate behind ALB HTTPS (frontend + productcatalog + cart + checkout + redis-cart) | [05](guides/setup/05-alb-dns-tls.md), [07](guides/setup/07-boutique-core-services.md) | — |
| FR-02 | Service Connect for inter-service discovery (gRPC-capable) | [07](guides/setup/07-boutique-core-services.md) | [ADR-0003](adr/0003-service-connect.md) |
| FR-03 | CI builds, scans, and pushes images to ECR with digest / immutable tag discipline | [08](guides/setup/08-ci-build-scan-push.md) | `services/images.yaml` |
| FR-04 | OIDC deploy registers task definition revisions and updates ECS services (rolling by default) | [09](guides/setup/09-ci-deploy.md) | [ADR-0002](adr/0002-ci-deploys-unlike-eks-gitops.md) |
| FR-05 | Frontend uses ECS native blue/green with health wait and documented rollback | [10](guides/setup/10-blue-green.md) | [ADR-0004](adr/0004-blue-green-native-vs-codedeploy.md) |
| FR-06 | Service Auto Scaling on CPU for Boutique services (ALB RequestCount optional). CPU target tracking on all 11 (70%, min 1 / max 2) | [07](guides/setup/07-boutique-core-services.md) | `terraform/modules/ecs_service` |
| FR-07 | CloudWatch logs per service, Container Insights, and 3–5 alarms (5xx, target health, CPU/memory, ALB latency) | [11](guides/setup/11-observability.md) | [operations](operations.md) |
| FR-08 | Manual destroy tears down `ref`; README marks **reference (torn down)** after proof | [14](guides/setup/14-teardown.md) | [teardown runbook](runbooks/teardown.md) |
| FR-09 | Remaining Boutique services in `ref` (11 total; loadgenerator optional / not required) | [07](guides/setup/07-boutique-core-services.md) | `services/` + `boutique.tf` |
| FR-10 | Optional: ADOT/X-Ray and/or ElastiCache replacing redis-cart | — | Deferred (Could) |

| NFR | Implication |
|-----|-------------|
| Security | Split execution vs task roles; least-privilege IAM; SG ALB→frontend + Service Connect; GHA→AWS OIDC (repo+branch pin); ECR scan + Trivy; Checkov; no secrets in Git — detail in [security](security.md) |
| Observability | CloudWatch-first (logs, metrics, alarms); tracing optional; light browse check only — deep SRE stays in boutique-gke-sre |
| Maintainability | Terraform modules; ADRs for Fargate / CI-deploy / Service Connect / blue-green; setup 01–14; teardown runbook |
| Cost | Short live window then destroy; desiredCount=1; small tasks; log retention **365d**; single NAT (or later endpoint experiment); monthly € ceiling still open |
| Availability | Multi-AZ public ALB; private Fargate tasks; blue/green proof on frontend — not multi-region |

## Constraints and assumptions

| Type | Statement | Validate early |
|------|-----------|----------------|
| Constraint | Fargate only — no EC2 launch type ([ADR-0001](adr/0001-fargate-not-ec2.md)) | Cluster/capacity provider config |
| Constraint | CI deploys with OIDC ([ADR-0002](adr/0002-ci-deploys-unlike-eks-gitops.md)) | Deploy workflow + trust policy |
| Constraint | Single region `eu-central-1`, single env `ref` | Terraform `envs/ref` |
| Constraint | Prefer native blue/green over CodeDeploy ([ADR-0004](adr/0004-blue-green-native-vs-codedeploy.md)) | Frontend service deployment controller |
| Assumption | AWS account can create VPC, ECS, ECR, ALB, ACM, IAM OIDC | Prerequisites setup topic |
| Assumption | Storefront `boutique-ecs.biroltilki.art`; Namecheap DNS + ACM DNS validation (Path B) | setup topic 05 |
| Assumption | Upstream Boutique images run on Fargate (non-root / RO FS best-effort) | First core deploy |

## High-level layers

| Layer | Responsibility | Primary path |
|-------|----------------|--------------|
| Infra | VPC, ALB, ECS cluster, ECR, IAM OIDC, secrets wiring | `terraform/` |
| Platform (ECS-native) | Service Connect, task roles, CPU autoscaling, alarms | `terraform/modules/*`, service settings |
| Apps | Image pins, task/service inputs for Boutique | `services/` |
| Observability | Logs, Container Insights, alarms (+ optional tracing) | Terraform + CloudWatch |
| CI | Lint/plan, build-scan-push, deploy, destroy | `.github/workflows/` |

## Component diagram

Alt text: Users reach an internet-facing ALB with ACM. The ALB targets the frontend Fargate service in private subnets. Backend Boutique services and redis-cart talk over ECS Service Connect. GitHub Actions authenticates with OIDC to push images to ECR and to register task definition revisions / update services. Secrets come from Secrets Manager or SSM into task definitions. Telemetry goes to CloudWatch.

```mermaid
graph TB
  subgraph Internet
    U[Users]
    GHA[GitHub Actions]
    GitRepo[(Git repository)]
  end

  subgraph AWS["AWS eu-central-1"]
    ACM[ACM]
    ECR[ECR]
    SM[Secrets Manager / SSM]
    CW[CloudWatch Logs / Metrics / Alarms]
    TFSTATE[(S3 + DynamoDB state)]

    subgraph VPC["VPC — 2 AZ"]
      ALB[ALB public subnets]
      NAT[NAT Gateway single]

      subgraph ECS["ECS cluster — Fargate"]
        FE[frontend]
        PC[productcatalog]
        CART[cart]
        CO[checkout]
        REDIS[redis-cart]
        SC[Service Connect / Cloud Map]
      end
    end
  end

  U -->|HTTPS| ALB
  ALB --> FE
  FE --> SC
  PC --> SC
  CART --> SC
  CO --> SC
  REDIS --> SC
  GHA -->|OIDC push| ECR
  GHA -->|OIDC deploy| ECS
  GHA --> GitRepo
  FE --> CW
  PC --> CW
  CART --> CW
  CO --> CW
  ECS --> SM
  ACM -.-> ALB
```

Proof **P01:** [`assets/images/architecture-overview.png`](../assets/images/architecture-overview.png) (rendered from the Mermaid above; source also at `assets/images/architecture-overview.mmd`).

## Key flows

### Request path

1. Client hits `https://boutique-ecs.biroltilki.art`.
2. ALB terminates TLS (ACM); HTTP redirects to HTTPS.
3. Target group forwards to healthy **frontend** tasks.
4. Frontend calls backend services over **Service Connect** (gRPC where Boutique uses gRPC).
5. Cart uses **redis-cart** (ECS task in Phase 1).

### Deploy path (not GitOps)

1. Change lands on the watched branch (app and/or service pins).
2. `build-scan-push`: build or retag → Trivy → push to ECR (digest + immutable tag).
3. `deploy` (OIDC): register new task definition revision → update ECS service (rolling) or run **native blue/green** for frontend.
4. Wait for stability / health; fail the job if the service does not become healthy.
5. Contrast: in boutique-eks-gitops, CI only opens digest MRs; Argo CD syncs. Here the pipeline **is** the deploy path ([ADR-0002](adr/0002-ci-deploys-unlike-eks-gitops.md)).

### Secrets

- Secrets live in **Secrets Manager** and/or **SSM SecureString**.
- Task definitions reference secrets by ARN/parameter name.
- **Never** commit secret values to Git. CI receives AWS credentials only via OIDC.

### Telemetry

- Application and agent logs → CloudWatch log groups (per service).
- Container Insights for CPU/memory and task-level views.
- Alarms on 5xx, unhealthy targets, CPU/memory, ALB latency.
- Optional later: ADOT sidecar or X-Ray on frontend + one or two backends (FR-10).

## Network and trust boundaries

| Boundary | Design |
|----------|--------|
| Edge | ALB in public subnets; only 443/80 from the internet |
| Workloads | Fargate tasks in private subnets; outbound via single NAT (default) |
| East-west | Service Connect ports between services; no public exposure of backends |
| ALB → app | Security group: ALB → frontend only |
| AWS API | Humans and CI use IAM; CI role trust pinned to GitHub repo + branch |
| Data plane secrets | Injected at task start; not baked into images |

CIDRs are not fixed in this document; they belong in Terraform variables and setup topics.

## Failure scenarios

| # | Failure | Detection | Recovery |
|---|---------|-----------|----------|
| 1 | Bad frontend revision | ALB unhealthy hosts / failed blue/green | Stop deploy; roll back to previous task definition revision; runbook |
| 2 | Backend or redis-cart down | Service unhealthy; checkout/cart errors in logs | Restart/redeploy service; scale or replace task; check Service Connect |
| 3 | Deploy IAM / OIDC misconfig | Deploy workflow fails AssumeRole | Fix trust (repo/branch); least-privilege deploy role |
| 4 | NAT or subnet exhaustion / AZ issue | Task placement failures; alarm on running count | Check capacity/AZ; restore networking; keep desiredCount small to limit blast radius |
| 5 | Image scan gate blocks push | Trivy/Checkov fails in CI | Fix findings or explicitly waive with documented risk (no silent bypass) |

## Observability approach

CloudWatch is the primary observability stack (ECS-native and sized for a short-lived reference):

- Logs: one log group pattern per service.
- Metrics: Container Insights + ALB metrics.
- Alarms: small set (3–5) covering availability and saturation.
- Dashboards: one simple ops view.
- Tracing: optional (FR-10), not required for the core reference.
- SLO depth: light browse-availability check only; full SRE catalog stays in boutique-gke-sre.

## Cost drivers

Order-of-magnitude drivers (exact monthly € still open):

- ALB hours
- Fargate vCPU/GB-hours (keep 0.25–0.5 vCPU, desiredCount=1)
- NAT Gateway hours + data
- CloudWatch log ingest/retention (**365 days**, not 7 — post-teardown debugging needs weeks of history; CMK skipped for cost)
- Optional: Fargate Spot for stateless services

Control: short live window → proof screenshots → **destroy** workflow.

## Tradeoffs

1. **Fargate vs EC2 launch type** — less node ops, easier teardown; less control over instance shape ([ADR-0001](adr/0001-fargate-not-ec2.md)).
2. **CI deploy vs GitOps** — matches common ECS AWS-native delivery; loses “Git is sole apply authority” — documented vs EKS sibling ([ADR-0002](adr/0002-ci-deploys-unlike-eks-gitops.md)).
3. **Service Connect vs mesh/K8s Services** — enough for Boutique gRPC discovery without a control plane ([ADR-0003](adr/0003-service-connect.md)).
4. **Native blue/green vs CodeDeploy** — aligns with current ECS direction; CodeDeploy kept as ADR alternative for environments that standardize on it ([ADR-0004](adr/0004-blue-green-native-vs-codedeploy.md)).
5. **redis-cart on ECS vs ElastiCache** — cheaper for Phase 1; managed cache deferred (FR-10).

## Component → path → setup topic

| Component | Repo path | Setup topic |
|-----------|-----------|-------------|
| VPC / subnets / NAT | `terraform/modules/vpc`, `terraform/envs/ref` | 04 |
| ALB + ACM listener | `terraform/modules/alb` | 05 |
| ECS cluster | `terraform/modules/ecs_cluster` | 04 |
| ECS services / SC / scaling | `terraform/modules/ecs_service`, `services/` | 07 |
| ECR | `terraform/modules/ecr` | 04 |
| GitHub OIDC IAM | `terraform/modules/iam_github_oidc` | 04 |
| Secrets wiring | `terraform/modules/secrets` | 06 |
| Image pins / task inputs | `services/` | 07 |
| CI workflows | `.github/workflows/` | 08 · 09 |
| Observability alarms | Terraform + CloudWatch | 11 |
| Teardown | destroy workflow + `docs/runbooks/` | 14 |

Setup topic IDs match [`guides/setup/`](guides/setup/).

## Related Boutique series

| Repo | Delivery model |
|------|----------------|
| boutique-gke-sre | GKE + SRE |
| boutique-aks-devsecops | AKS + DevSecOps |
| boutique-eks-gitops | EKS + GitOps (CI never deploys) |
| **boutique-ecs-fargate** | ECS Fargate + Service Connect + CI deploy |

## Open questions (architecture)

Still open (do not invent answers here):

- Monthly cost ceiling (€) for the live window
- Cosign required vs optional
- NAT Gateway vs VPC endpoints as the long-term default (live `ref` uses single NAT)

Decided for live `ref`: full **11** Boutique services (not core-only).

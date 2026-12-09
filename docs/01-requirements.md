# Requirements — boutique-ecs-fargate

Derived from `project-context.md`. Requirements only — no architecture rewrite, ROADMAP, or setup topic bodies.

## Functional requirements

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-01 | Deploy Online Boutique core path on ECS Fargate (frontend + productcatalog + cart + checkout + redis-cart) behind ALB with HTTPS | Must |
| FR-02 | Service Connect provides inter-service discovery (gRPC-capable) for Boutique services | Must |
| FR-03 | CI builds, scans, and pushes images to ECR with digest / immutable tag discipline | Must |
| FR-04 | Deploy pipeline (OIDC) registers new task definition revisions and updates ECS services (rolling by default) | Must |
| FR-05 | At least one service (frontend preferred) uses ECS native blue/green with health wait and documented rollback | Must |
| FR-06 | Service Auto Scaling on CPU for Boutique services (ALB RequestCount optional follow-up). CPU target tracking is active on all 11 services. | Must |
| FR-07 | CloudWatch logs per service, Container Insights, and 3–5 alarms (5xx, target health, CPU/memory, ALB latency) | Must |
| FR-08 | Manual destroy workflow tears down the reference environment; README marks reference (torn down) after proof | Must |
| FR-09 | Remaining Boutique services (recommendation, currency, shipping, email, ad, payment; loadgenerator optional). Delivered in `ref` as 11 services (no loadgenerator). | Should |
| FR-10 | Optional: ADOT or X-Ray on frontend + 1–2 critical services; optional ElastiCache replacing redis-cart task | Could |

## Non-functional requirements

| Category | Requirement |
|----------|-------------|
| Security | Task execution role ≠ task role; least-privilege IAM; SG: ALB→frontend, Service Connect between services; GHA→AWS OIDC (repo+branch pin), no static keys; ECR scan-on-push + Trivy fail on critical; Checkov/tfsec on Terraform; non-root / read-only root FS where images allow |
| Observability | CloudWatch-first (logs, metrics, alarms); tracing optional (ADOT/X-Ray); light browse availability SLO with cross-link to boutique-gke-sre |
| Maintainability | Terraform modules; ADRs for Fargate-not-EC2, CI-deploys-unlike-eks, Service Connect, blue/green-native-vs-CodeDeploy; docs/setup topics; teardown runbook |
| Cost | Short live window (days–2 weeks) then destroy; desiredCount=1; small tasks (0.25–0.5 vCPU); log retention **365d** (not 7d — post-teardown debugging needs weeks of history; Checkov CKV_AWS_338); single NAT (or later endpoint/NAT-less experiment); Fargate Spot for stateless where safe; monthly € ceiling still an open question |
| Availability | Multi-AZ public ALB; private Fargate tasks; blue/green proof on selected service — not multi-region |

## Hard rules

- No Kubernetes.
- Git produces image + task definition revision; ECS service updates are AWS-native (rolling + selected blue/green).
- CI deploys via OIDC here; contrast with boutique-eks-gitops is intentional and ADR-documented.

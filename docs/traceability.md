# Traceability

Maps requirements from [`01-requirements.md`](01-requirements.md) / [`project-context.md`](../project-context.md) to architecture, plan phases, setup topics, and ADRs.

Setup topic IDs are listed in [`guides/implementation-plan.md`](guides/implementation-plan.md) and frozen under [`guides/setup/`](guides/setup/).

## Functional requirements

| ID | Architecture | Plan phase | Setup topics | ADR | Coverage |
|----|--------------|------------|--------------|-----|----------|
| FR-01 | Request path; ALB → frontend; core services | 3–4 | 05, 07 | — | covered |
| FR-02 | Service Connect | 4 | 07 | [0003](adr/0003-service-connect.md) | covered |
| FR-03 | Deploy path build/scan/push; ECR | 5 | 08 | — | covered |
| FR-04 | Deploy path OIDC update-service | 5 | 09 | [0002](adr/0002-ci-deploys-unlike-eks-gitops.md) | covered |
| FR-05 | Progressive delivery / blue-green | 6 | 10 | [0004](adr/0004-blue-green-native-vs-codedeploy.md) | covered |
| FR-06 | CPU autoscaling on all ECS services (70%, min 1 / max 2); RequestCount optional | 4 | 07 | — | covered (CPU) |
| FR-07 | Observability approach | 7 | 11 | — | covered |
| FR-08 | Teardown / cost control | 10 | 14 | — | covered |
| FR-09 | Full Boutique set in `ref` (11 services) | `services/` + `boutique.tf` | 07 | — | covered |
| FR-10 | Optional tracing / ElastiCache | noted optional | — | — | uncovered (feature later) |

## Non-functional requirements

| Category | Architecture | Plan phase | Setup topics | ADR | Coverage |
|----------|--------------|------------|--------------|-----|----------|
| Security | Trust boundaries; secrets flow | 5, 8 | 06, 08, 12 | 0002 | covered (detail in topic 12) |
| Observability | CloudWatch-first section | 7 | 11 | — | covered |
| Maintainability | Layers; path map; ADRs | 1–2 | 01–02 | 0001–0004 | covered |
| Cost | Cost drivers; teardown | 8, 10 | 12, 14 | 0001 | covered |
| Availability | Multi-AZ ALB; failure table | 3–6 | 05, 07, 10 | 0004 | covered |

## ADR coverage

| ADR | Primary FR/NFR | Plan phases |
|-----|----------------|-------------|
| [0001](adr/0001-fargate-not-ec2.md) | Maintainability / Cost | 2 |
| [0002](adr/0002-ci-deploys-unlike-eks-gitops.md) | FR-04; Security | 5 |
| [0003](adr/0003-service-connect.md) | FR-02 | 4 |
| [0004](adr/0004-blue-green-native-vs-codedeploy.md) | FR-05 | 6 |

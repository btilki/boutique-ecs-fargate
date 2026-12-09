# Security

Controls and explicit out-of-scope items for the boutique-ecs-fargate reference. Setup topic 12 is the hardening review gate.

## Implemented controls

| Area | What is in place |
|------|------------------|
| Identity | GitHub Actions → AWS via OIDC; deploy/destroy trust pinned to immutable `sub` (`repo:ORG@id/REPO@id:ref:refs/heads/main`); push role allows the same repo prefix; no long-lived CI keys in GitHub |
| Task IAM | Separate **execution** and **task** roles ([module secrets](../terraform/modules/secrets/)); **O03** captured |
| Network | Public ALB 80/443 only; Fargate tasks in private subnets; east-west via security group self-ref + Service Connect |
| Images | ECR scan-on-push; CI Trivy fail on CRITICAL/HIGH with documented [`.github/trivy/upstream-mirror.trivyignore`](../.github/trivy/upstream-mirror.trivyignore) for Boutique `v0.10.5` bases; immutable tags on push workflow; **O02** captured |
| IaC gates | `terraform fmt` / `validate`; Checkov via `ci-terraform.yml` + documented skips in [`.checkov.yaml`](../.checkov.yaml) |
| Secrets | Secrets Manager for redis password material; values not committed (redis may run passwordless on private Service Connect in this reference — enable `requirepass` before exposing it further) |
| Deploy contrast | CI **does** deploy here ([ADR-0002](adr/0002-ci-deploys-unlike-eks-gitops.md)); deploy role is branch-pinned |
| Progressive delivery | Circuit breaker rollback on services; frontend uses ECS native **BLUE_GREEN** with dual target groups (`fe` / `fe-g`) and an ECS infrastructure role for listener weight shifts ([ADR-0004](adr/0004-blue-green-native-vs-codedeploy.md)); **P07** captured |
| Observability | Container Insights; five CloudWatch metric alarms (ALB 5xx / latency / unhealthy on primary TG, frontend CPU / memory) + dashboard; no SNS actions in ref; **O01** alarm test captured |

## Out of scope / not claimed

| Topic | Note |
|-------|------|
| Kubernetes admission (Kyverno, etc.) | Out of scope — no cluster API server |
| Cosign sign/attest | Optional — not required for this reference path |
| Org-SCP / least-privilege **destroy** | Destroy role is service-scoped but still broad (`*` resources) for full `terraform destroy`; manual confirm only — not multi-account tight |
| Multi-account / org SCPs | Single-account `ref` only |
| Always-on SLA / 24×7 paging | Short-lived reference; teardown after proof; alarms have no SNS actions |
| Zero Trivy findings | Upstream Boutique Dockerfiles still carry accepted CVEs listed in the ignore file — gate stays on, list is reviewed |
| Full Boutique 11-service attack surface review | Eleven services run in `ref`; this is not a penetration test |

## Cost-related hardening

- Single NAT Gateway
- `desiredCount=1` on all services
- Log retention **365** days (Checkov CKV_AWS_338); CMK on log groups skipped for cost — see `.checkov.yaml`
- Frontend task size 0.5 vCPU / 1 GiB; other services stay lean
- Fargate Spot capacity provider available (opt-in per service)
- Destroy workflow / topic 14 to stop billables

## Topic 12 review notes

| Check | Result |
|-------|--------|
| `terraform fmt` / `validate` / Checkov | Pass (skips documented) |
| Execution ≠ task role | Pass |
| ALB SG public ingress | 80/443 only |
| Deploy OIDC `sub` | Immutable + `main` only |
| Frontend strategy | `BLUE_GREEN` + circuit breaker |
| O02 / O03 | Already captured |

## Related

- [architecture.md](architecture.md) — trust boundaries
- [ADR index](adr/README.md)
- [security-fc-review.md](security-fc-review.md) — FC baseline findings
- Setup topics 08, 09, 10, 11, 12, 14

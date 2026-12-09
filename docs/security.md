# Security

Controls and **non-claims** for the boutique-ecs-fargate reference. Setup topic 12 is the hardening review gate.

## Implemented controls

| Area | What is in place |
|------|------------------|
| Identity | GitHub Actions → AWS via OIDC (repo + branch pin on deploy/destroy); no long-lived CI keys in GitHub |
| Task IAM | Separate **execution** and **task** roles ([module secrets](../terraform/modules/secrets/)) |
| Network | Public ALB 80/443 only; Fargate tasks in private subnets; east-west via security group self-ref + Service Connect |
| Images | ECR scan-on-push; CI Trivy fail on CRITICAL/HIGH; immutable tags on push workflow |
| IaC gates | `terraform fmt` / `validate`; Checkov via `ci-terraform.yml` + `.checkov.yaml` |
| Secrets | Secrets Manager for redis password material; values not committed (Phase 1 redis may run passwordless on private SC — tighten when enabling `requirepass`) |
| Deploy contrast | CI **does** deploy here ([ADR-0002](adr/0002-ci-deploys-unlike-eks-gitops.md)); deploy role is branch-pinned |
| Progressive delivery | Circuit breaker rollback; dual frontend target groups for blue/green proofs ([ADR-0004](adr/0004-blue-green-native-vs-codedeploy.md)) |

## Intentionally not claimed

| Topic | Note |
|-------|------|
| Kubernetes admission (Kyverno, etc.) | Out of scope — no cluster API server |
| Cosign sign/attest | Optional open question — not required for this reference path |
| Org-SCP / least-privilege **destroy** | Destroy role is service-scoped but still broad (`*` resources) for full `terraform destroy`; manual confirm only — not multi-account tight |
| Multi-account / org SCPs | Single-account `ref` only |
| Always-on SLA / 24×7 paging | Short-lived reference; teardown after proof |
| Full Boutique 11-service attack surface review | Core path first; Phase 2b expands services |

## Cost-related hardening

- Single NAT Gateway
- `desiredCount=1`
- Log retention 365 days (Checkov CKV_AWS_338); CMK on log groups skipped for cost — see `.checkov.yaml`
- Fargate Spot capacity provider available (opt-in per service)
- Destroy workflow / topic 14 to stop billables

## Related

- [architecture.md](architecture.md) — trust boundaries
- [ADR index](adr/README.md)
- Setup topics 08, 09, 12, 14

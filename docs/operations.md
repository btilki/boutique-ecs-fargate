# Operations

Day-2 notes for the ECS Fargate reference environment (`ref` in `eu-central-1`).

CloudWatch-first ops for env `ref` (setup topic 11). Deep SRE (SLO catalogs, game days) stays in boutique-gke-sre.

## What operators watch

| Signal | Where |
|--------|--------|
| Service health | ECS console / CLI; ALB target health |
| Logs | CloudWatch log groups `/ecs/boutique-ecs-fargate/*` (**365-day** retention in Terraform / Checkov CKV_AWS_338 — chosen over 7d so post-teardown debugging keeps weeks of history; CMK skipped — see `.checkov.yaml`) |
| Saturation | Container Insights + ECS CPU/memory alarms; CPU autoscaling (target 70%, min 1 / max 2) on all Boutique services |
| Edge | ALB 5xx / unhealthy / latency alarms |
| Dashboard | CloudWatch dashboard `boutique-ecs-fargate-ref` |
| Deployments | GitHub Actions deploy + task definition revisions |

## Common actions

| Action | Start here |
|--------|------------|
| Scale / capacity | Application Auto Scaling targets on each `boutique-ecs-fargate-*` service (CPU 70%); `desiredCount` stays 1 unless scale-out fires |
| Rolling deploy | [deployment](guides/deployment.md) |
| Blue/green / rollback | setup topic 10 · [rollback-blue-green](runbooks/rollback-blue-green.md) |
| Readiness + proof | setup topic 13 · [proof checklist](proof-screenshots-checklist.md) |
| Teardown | setup topic 14 · [teardown runbook](runbooks/teardown.md) · [destroy.yml](../.github/workflows/destroy.yml) |
| Rebuild | [getting-started](guides/getting-started.md) |

## Related

- [architecture.md](architecture.md) — failure scenarios
- Optional alarm-test proof shot **O01**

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
| Scale / capacity | [scale-cpu](runbooks/scale-cpu.md) · Auto Scaling CPU 70% (min 1 / max 2) |
| Rolling deploy | [deploy-rolling](runbooks/deploy-rolling.md) · [deployment](guides/deployment.md) |
| Upgrade images | [upgrade-images](runbooks/upgrade-images.md) |
| TLS / secrets rotate | [rotate-tls-secrets](runbooks/rotate-tls-secrets.md) |
| Alarm triage | [alarm-triage](runbooks/alarm-triage.md) |
| Incident restore | [incident-restore](runbooks/incident-restore.md) |
| Blue/green / rollback | setup topic 10 · [rollback-blue-green](runbooks/rollback-blue-green.md) |
| Readiness + proof | setup topic 13 · [proof checklist](proof-screenshots-checklist.md) |
| Teardown | setup topic 14 · [teardown](runbooks/teardown.md) · [destroy.yml](../.github/workflows/destroy.yml) |
| Rebuild | [getting-started](guides/getting-started.md) · [setup](guides/setup/README.md) |

## Related

- [architecture.md](architecture.md) — failure scenarios
- [runbooks/](runbooks/README.md) — full day-2 index
- Optional alarm-test proof shot **O01**

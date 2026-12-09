# Runbooks

Operator procedures for the boutique-ecs-fargate reference. Rebuild bootstrap stays in [`../guides/setup/`](../guides/setup/README.md) — these pages are day-2 under pressure.

Use [`../operations.md`](../operations.md) for the lifecycle narrative; use these files for **commands and ordered checks**.

| Runbook | One-line description |
|---------|----------------------|
| [deploy-rolling.md](deploy-rolling.md) | OIDC rolling deploy / promote |
| [upgrade-images.md](upgrade-images.md) | Build-scan-push → pin → deploy |
| [scale-cpu.md](scale-cpu.md) | CPU autoscaling (70%, min 1 / max 2) |
| [rotate-tls-secrets.md](rotate-tls-secrets.md) | ACM/DNS Path B + Secrets Manager rotation pattern |
| [alarm-triage.md](alarm-triage.md) | ALB / ECS CloudWatch alarms |
| [incident-restore.md](incident-restore.md) | Restore storefront / core path |
| [rollback-blue-green.md](rollback-blue-green.md) | Frontend revision / BG rollback |
| [teardown.md](teardown.md) | Ordered destroy (topic 14) |

## Rule

Runbooks must match what the live (or last closed) reference actually supported. Prefer links to setup validation over duplicated CLI walls. No real secrets in these files.

## Related

- [operations.md](../operations.md)
- [security.md](../security.md)
- Dashboard: `boutique-ecs-fargate-ref`

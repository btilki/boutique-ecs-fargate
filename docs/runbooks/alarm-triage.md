# Runbook: Alarm triage (ALB / ECS)

## Symptoms

- CloudWatch alarm in **ALARM** (or flapping ALARM ↔ OK)
- Dashboard `boutique-ecs-fargate-ref` shows red widgets
- Pages slow or 5xx on the storefront

## Impact

Availability or saturation signal for the short-lived `ref`. Alarms in this reference have **no SNS actions** — you must watch Console/CLI ([security.md](../security.md)).

## Immediate actions

1. Note alarm name and timestamp.
2. Confirm region `eu-central-1`.
3. Open dashboard `boutique-ecs-fargate-ref`.

## Diagnosis

| Alarm (name prefix `boutique-ecs-fargate-`) | Likely meaning | First checks |
|---------------------------------------------|----------------|--------------|
| `alb-5xx` | ALB/backend generating 5xx | Target health; frontend logs; recent deploy |
| `alb-unhealthy-hosts` | Primary TG (`fe`) unhealthy hosts | ECS tasks running?; SG; health check path |
| `alb-target-latency` | Slow targets | CPU/mem; downstream Service Connect; redis-cart |
| `frontend-cpu` | Frontend CPU high | Scale policy; traffic; bad revision |
| `frontend-memory` | Frontend memory high | Task size; leak; restart |

```bash
REGION=eu-central-1
aws cloudwatch describe-alarms --region "$REGION" \
  --alarm-name-prefix boutique-ecs-fargate \
  --state-value ALARM \
  --query 'MetricAlarms[].{name:AlarmName,state:StateValue,reason:StateReason}' \
  --output table
```

## Mitigation / rollback

1. If after deploy → [rollback-blue-green](rollback-blue-green.md) or [deploy-rolling](deploy-rolling.md) with last good digest.
2. If capacity → [scale-cpu](scale-cpu.md).
3. If edge/TLS → [rotate-tls-secrets](rotate-tls-secrets.md) / topic 05.
4. Broader outage → [incident-restore](incident-restore.md).
5. End of live window → [teardown](teardown.md).

## Validation

- Alarm state **OK**
- Dashboard widgets recover
- Optional: recreate **O01** pattern (ALARM→OK) only on a live `ref`

## Prevention

- Keep desiredCount and task size small
- Digest + Trivy before deploy
- Do not leave `ref` up unattended (no SNS paging by design)

## Related alarms / links

- Setup topic 11
- [operations.md](../operations.md)

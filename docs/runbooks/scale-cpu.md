# Runbook: CPU autoscaling

## Symptoms

- Tasks under CPU pressure; ALB latency rising
- Need to confirm scale-out / scale-in for a Boutique service
- `desiredCount` unexpected after load

## Impact

This reference uses Application Auto Scaling **CPU target tracking** (70%, min 1 / max 2) on each `boutique-ecs-fargate-*` service. Cost rises if scale-out sticks at max.

## Immediate actions

1. Open CloudWatch dashboard `boutique-ecs-fargate-ref` and frontend CPU/memory alarms.
2. Do not raise `max` in a panic without a cost note — default max is **2**.

## Diagnosis

```bash
REGION=eu-central-1
CLUSTER=boutique-ecs-fargate-ref
SERVICE=boutique-ecs-fargate-frontend

aws ecs describe-services --region "$REGION" --cluster "$CLUSTER" --services "$SERVICE" \
  --query 'services[0].{desired:desiredCount,running:runningCount,pending:pendingCount}' --output table

aws application-autoscaling describe-scalable-targets --region "$REGION" \
  --service-namespace ecs \
  --resource-ids "service/${CLUSTER}/${SERVICE}" \
  --output table

aws application-autoscaling describe-scaling-policies --region "$REGION" \
  --service-namespace ecs \
  --resource-id "service/${CLUSTER}/${SERVICE}" \
  --output table
```

## Mitigation / steps

| Goal | Action |
|------|--------|
| Temporary capacity | Raise service `desiredCount` via Console/CLI **or** wait for CPU policy (if CPU ≥ target) |
| Lasting change | Edit Terraform `ecs_service` autoscaling vars / module defaults → plan/apply (setup topic 07 ownership) |
| Stop scale-out cost | Reduce load; confirm policy target still 70%; tear down if the live window is over (topic 14) |

```bash
# Manual bump (example) — prefer Terraform for durable changes
aws ecs update-service --region "$REGION" --cluster "$CLUSTER" \
  --service "$SERVICE" --desired-count 2
```

## Validation

- `runningCount` matches new desired
- CPU/latency alarms return to OK
- Scalable target min/max still 1/2 unless you intentionally changed Terraform

## Rollback

Set `desired-count` back to **1** (reference default) or re-apply Terraform from `envs/ref`.

## Prevention

- Keep live window short
- Loadgenerator optional and off by default
- Alarms: `boutique-ecs-fargate-frontend-cpu`, `…-frontend-memory`, `…-alb-target-latency`

## Related alarms / links

- [operations.md](../operations.md)
- Setup topic 07 / 11

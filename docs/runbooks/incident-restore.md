# Runbook: Incident restore (ref)

## Symptoms

- Storefront 5xx / timeout
- Checkout or cart failures
- Multiple ECS services unhealthy after deploy or AZ blip

## Impact

Reference demo unavailable. Prefer restore service health over destroy unless you are ending the live window.

## Immediate actions

1. Region `eu-central-1`; cluster `boutique-ecs-fargate-ref`.
2. Check [alarm-triage](alarm-triage.md) for which alarm fired.
3. Do **not** delete the state bucket while resources exist ([teardown](teardown.md)).

## Diagnosis

```bash
REGION=eu-central-1
CLUSTER=boutique-ecs-fargate-ref

aws ecs describe-services --region "$REGION" --cluster "$CLUSTER" \
  --services boutique-ecs-fargate-frontend boutique-ecs-fargate-checkout boutique-ecs-fargate-cart \
  --query 'services[].{name:serviceName,running:runningCount,desired:desiredCount,taskDef:taskDefinition}' \
  --output table

aws elbv2 describe-target-health --region "$REGION" \
  --target-group-arn "<FRONTEND_TG_ARN>" \
  --query 'TargetHealthDescriptions[].{id:Target.Id,state:TargetHealth.State,reason:TargetHealth.Reason}' \
  --output table

aws logs tail /ecs/boutique-ecs-fargate/frontend --region "$REGION" --since 15m --format short | tail -n 50
```

## Mitigation / rollback

| Situation | Action |
|-----------|--------|
| Bad frontend revision | [rollback-blue-green](rollback-blue-green.md) |
| Single backend down | Force new deployment on that service; check Service Connect / Cloud Map |
| redis-cart down | Restart redis-cart; verify secret injection; cart/checkout after |
| NAT / task placement | Check task stopped reasons; subnet/ENI capacity; keep desiredCount small |
| OIDC deploy broken | Fix trust `sub` / role; do not paste long-lived keys |
| Live window over | [teardown](teardown.md) — stop cost |

```bash
aws ecs update-service --region "$REGION" --cluster "$CLUSTER" \
  --service boutique-ecs-fargate-<name> --force-new-deployment
```

## Validation

- Targets healthy; alarms OK
- `curl -sI https://<hostname>/` → 200/302
- Add-to-cart or checkout path works

## Prevention

- Digest deploys + Trivy
- Circuit breaker / blue-green on frontend
- Five CloudWatch alarms + dashboard `boutique-ecs-fargate-ref`
- Short live window then destroy

## Related alarms / links

- [architecture.md](../architecture.md) failure scenarios
- [operations.md](../operations.md)
- Setup topics 09–11 · 14

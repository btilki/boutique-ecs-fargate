# Runbook: Frontend rollback (rolling / blue-green)

## Symptoms

- Deploy workflow failed or `services-stable` timed out
- ALB target unhealthy after a new task definition revision
- Blue/green bake failed; traffic should return to the previous revision

## Impact

Storefront errors or elevated 5xx for `ref`. Other Boutique services may still be healthy.

## Immediate actions

1. Confirm region `eu-central-1` and cluster `boutique-ecs-fargate-ref`.
2. Do **not** run destroy (topic 14) to “fix” a bad frontend revision.

## Diagnosis

```bash
CLUSTER=boutique-ecs-fargate-ref
SERVICE=boutique-ecs-fargate-frontend

aws ecs describe-services --cluster "$CLUSTER" --services "$SERVICE" \
  --query 'services[0].{taskDef:taskDefinition,events:events[0:5]}' --output json

aws ecs list-tasks --cluster "$CLUSTER" --service-name "$SERVICE" --desired-status STOPPED
# Inspect stopped reason on the newest stopped task
```

## Mitigation / rollback

### A — Previous task definition revision (always available)

```bash
FAMILY=boutique-ecs-fargate-frontend
# Pick the last known-good revision (example: N-1)
GOOD_REV=<N-1>

aws ecs update-service \
  --cluster boutique-ecs-fargate-ref \
  --service boutique-ecs-fargate-frontend \
  --task-definition "${FAMILY}:${GOOD_REV}" \
  --force-new-deployment

aws ecs wait services-stable \
  --cluster boutique-ecs-fargate-ref \
  --services boutique-ecs-fargate-frontend
```

### B — Circuit breaker auto-rollback

If deployment circuit breaker is enabled (topic 10 Terraform), ECS may already have rolled back. Confirm the service `taskDefinition` matches the previous revision.

### C — Native blue/green abort

If you started an ECS blue/green deployment in Console/CLI, use the service deployment UI/API to stop the deployment and keep the primary (blue) target group. See [setup topic 10](../guides/setup/10-blue-green.md).

## Prevention

- Deploy digests that already passed Trivy (topic 08).
- Prefer `deploy.yml` with `@sha256` URIs.
- Keep desiredCount=1 and circuit breaker rollback enabled on frontend.

## Related

- [ADR-0004](../adr/0004-blue-green-native-vs-codedeploy.md)
- [deployment guide](../guides/deployment.md)
- Proof shot **P07**

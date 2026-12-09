# Runbook: Rolling deploy (OIDC)

## Symptoms

- Need a new task definition revision on a rebuilt `ref`
- `deploy.yml` failed mid-update
- Service stuck on an old image digest

## Impact

One Boutique service (or all via `service=all`) may briefly lose tasks during rolling replace. Frontend may use blue/green instead — see [rollback-blue-green](rollback-blue-green.md) and setup topic 10.

## Immediate actions

1. Confirm you are not tearing down (`destroy.yml` / topic 14).
2. Confirm OIDC deploy variable `AWS_ROLE_GHA_DEPLOY_ARN` is set.
3. Prefer a scanned ECR digest from `build-scan-push` / `services/images.yaml`.

## Diagnosis

```bash
REGION=eu-central-1
CLUSTER=boutique-ecs-fargate-ref
SERVICE=boutique-ecs-fargate-<name>   # e.g. frontend

aws ecs describe-services --region "$REGION" --cluster "$CLUSTER" --services "$SERVICE" \
  --query 'services[0].{status:status,taskDef:taskDefinition,desired:desiredCount,running:runningCount}' \
  --output table
```

## Mitigation / steps

1. Actions → **deploy** → **Run workflow**.
2. Inputs: `service` = short name (or `all`); `image_uri` = full URI with `@sha256:…` when deploying one service.
3. Wait for green. Capture revision:

```bash
aws ecs describe-task-definition --task-definition boutique-ecs-fargate-<name> \
  --query 'taskDefinition.{rev:revision,image:containerDefinitions[0].image}' --output table
```

4. Local/CLI equivalent is not preferred for this reference — OIDC path is the documented contract ([deployment](../guides/deployment.md), setup topic 09).

## Validation

- Workflow green; `runningCount` == `desiredCount`
- ALB target healthy for frontend
- Optional: proof **P05** pattern (Actions + revision)

## Rollback

[rollback-blue-green.md](rollback-blue-green.md) — pin previous task definition revision.

## Prevention

- Digest pins in `services/images.yaml`
- Trivy gate before push
- Circuit breaker on services (topic 10)

## Related alarms / links

- Dashboard: `boutique-ecs-fargate-ref`
- Alarms: `boutique-ecs-fargate-alb-5xx`, `…-alb-unhealthy-hosts`, `…-frontend-cpu`, `…-frontend-memory`
- Setup: [09-ci-deploy](../guides/setup/09-ci-deploy.md)

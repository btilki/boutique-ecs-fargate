# Runbook: Upgrade Boutique images

## Symptoms

- Need a newer Boutique release / digest in ECR
- Trivy gate failed on current pins
- Services still on an old task definition revision

## Impact

All consumers of a service image move together when you deploy. Wrong digest → failed tasks or Trivy blocks push.

## Immediate actions

1. Do not push `:latest` as the source of truth.
2. Run **build-scan-push** before **deploy**.
3. Update `services/images.yaml` pins after a successful push.

## Diagnosis

```bash
# Example: list frontend images
aws ecr describe-images --region eu-central-1 \
  --repository-name boutique-ecs-fargate/frontend \
  --query 'sort_by(imageDetails,& imagePushedAt)[-5:].{tags:imageTags,digest:imageDigest,pushed:imagePushedAt}' \
  --output table

grep -n 'frontend\|digest' services/images.yaml | head
```

## Mitigation / steps

1. Actions → **build-scan-push** → Run workflow (matrix includes the 11 Boutique services used in `ref`).
2. Confirm Trivy green (or intentional ignore updates reviewed in `.github/trivy/upstream-mirror.trivyignore`).
3. Copy new digests into `services/images.yaml` (and local `terraform.tfvars` overrides if you use them).
4. Actions → **deploy** with digest URI(s) — see [deploy-rolling](deploy-rolling.md).
5. Frontend progressive delivery: setup topic 10 / [rollback-blue-green](rollback-blue-green.md).

## Validation

- ECR shows new digest / immutable tag (**P06** pattern)
- Deploy green; new task definition revision (**P05** pattern)
- Storefront + checkout happy path when `ref` is live

## Rollback

Redeploy previous digest from ECR; or pin prior revision via [rollback-blue-green](rollback-blue-green.md).

## Prevention

- Immutable tags + digest pins
- Trivy CRITICAL/HIGH gate
- Review ignore file on every base bump

## Related alarms / links

- Workflows: `build-scan-push.yml`, `deploy.yml`
- Setup topics 08 · 09
- [deployment.md](../guides/deployment.md)

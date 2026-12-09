# Runbook: TLS and secrets rotation pattern

## Symptoms

- ACM certificate nearing expiry or DNS validation broken
- Redis / app secret material must rotate
- Storefront HTTPS fails after DNS or Namecheap changes

## Impact

HTTPS edge (`boutique-ecs.biroltilki.art`) or cart/redis auth can break. This reference used **Namecheap Path B** + ACM DNS validation (setup topic 05) and Secrets Manager for redis password material (topic 06).

## Immediate actions

1. Do not commit rotated values to Git.
2. Confirm region `eu-central-1`.
3. Prefer Terraform-owned ACM + secret resources over Console-only edits when rebuilding.

## Diagnosis

```bash
# ACM (replace ARN from terraform output when ref is live)
aws acm describe-certificate --region eu-central-1 \
  --certificate-arn "<ACM_CERTIFICATE_ARN>" \
  --query 'Certificate.{Status:Status,NotAfter:NotAfter}' --output table

# Secret metadata (no value printed)
aws secretsmanager describe-secret --region eu-central-1 \
  --secret-id "boutique-ecs-fargate/redis-cart/password" \
  --query '{Name:Name,Rotated:LastRotatedDate,Changed:LastChangedDate}' --output table
```

## Mitigation / steps

### A — ACM / DNS (Path B)

1. ACM Console → certificate for the storefront hostname → status **Issued**.
2. If **Pending validation**, fix Namecheap CNAME Host/Value (setup topic 05).
3. Confirm storefront CNAME `boutique-ecs` → ALB DNS.
4. After rebuild apply: `enable_https_listener = true` only when Issued.

### B — Secrets Manager redis password

1. Put a new secret value in Secrets Manager (Console or CLI) for the redis secret id used by Terraform.
2. Force new deployment of `boutique-ecs-fargate-redis-cart` and dependents that read the secret:

```bash
aws ecs update-service --region eu-central-1 \
  --cluster boutique-ecs-fargate-ref \
  --service boutique-ecs-fargate-redis-cart \
  --force-new-deployment
```

3. If redis was passwordless in a prior window, enable `requirepass` before exposing beyond private Service Connect ([security.md](../security.md)).

## Validation

- ACM **Issued**; `curl -sI https://<hostname>/` → 200/302 when frontend healthy
- Tasks start; no `ResourceInitializationError` on secrets
- Cart/checkout still works after redis restart

## Rollback

- DNS: restore previous Namecheap CNAME values
- Secret: restore previous Secrets Manager version; force new deployment again

## Prevention

- Keep validation CNAMEs documented in topic 05
- Never store secret values in `terraform.tfvars` committed to Git
- Proof **O04** when cert issues

## Related alarms / links

- Setup [05-alb-dns-tls](../guides/setup/05-alb-dns-tls.md) · [06-secrets](../guides/setup/06-secrets.md)
- [security.md](../security.md)

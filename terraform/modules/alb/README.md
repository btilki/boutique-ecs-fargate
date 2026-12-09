# Module: alb

Purpose: internet-facing ALB, ACM certificate, HTTP→HTTPS redirect, dual frontend target groups (blue `fe` + green `fe-g`, IP mode for Fargate).

| Input | Notes |
|-------|--------|
| `hostname` | Public DNS name |
| `route53_zone_id` | Optional — Route53 validation + alias; empty = Namecheap Path B |
| `enable_https_listener` | Path B: `true` only after ACM is Issued |

When HTTPS is on, the **default** HTTPS listener action forwards to both TGs with live-matching weights (green `fe-g` = 100, blue `fe` = 0). `frontend_https_listener_rule_arn` resolves that default rule ARN (via AWS CLI lookup) for ECS `advancedConfiguration.production_listener_rule`. After a later BG shift, weights may drift until the next apply or until you refresh the coded weights.

Frontend tasks attach in topic 07. Proof: **O04** (ACM Issued), **P02** (HTTPS 200 when app is up).

Requires AWS CLI on the machine running `terraform plan` / `apply` when HTTPS is enabled.

# Module: alb

Purpose: internet-facing ALB, ACM certificate, HTTP→HTTPS redirect, frontend target group (IP mode for Fargate).

| Input | Notes |
|-------|--------|
| `hostname` | Public DNS name |
| `route53_zone_id` | Optional — Route53 validation + alias; empty = Namecheap Path B |
| `enable_https_listener` | Path B: `true` only after ACM is Issued |

Frontend tasks attach in topic 07. Proof: **O04** (ACM Issued), **P02** (HTTPS 200 when app is up).

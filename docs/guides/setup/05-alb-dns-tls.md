# 05 — ALB, DNS, TLS

## Purpose

Expose the reference over HTTPS: internet-facing ALB, ACM certificate, HTTP→HTTPS redirect, and a frontend target group (empty until topic 07). Optional Route53 alias when you own the zone.

## When to use

After [04 — Network, ECS, ECR, IAM](04-network-ecs-ecr-iam.md). Before [06 — Secrets](06-secrets.md).

## Prerequisites

| Need | Notes |
|------|--------|
| Topic 04 | VPC + cluster applied (or about to re-apply with ALB module) |
| Hostname | `boutique-ecs.biroltilki.art` (decided) |
| DNS | **Namecheap** (Path B) — create ACM validation + storefront CNAMEs there; `route53_zone_id = ""` |

## Context

Edge TLS matches the Boutique series HTTPS story. Frontend tasks register into the target group in topic 07. Until then, HTTPS may return 502/503 — that is expected.

**Proof reminder — O04:** when ACM status is **Issued**, capture `assets/images/proof-o04-acm-issued.png` and mark O04 done in the checklist.

## Steps

### Step 1 — Set hostname (and optional zone) in tfvars

| | |
|--|--|
| **Goal** | Fill `hostname` and optional `route53_zone_id` |
| **Why** | ACM and alias need a real name |
| **Commands** | Edit tfvars |
| **Expected** | No `<HOSTNAME>` placeholders left |
| **Validation** | `grep` shows real values |

```bash
cd "$(git rev-parse --show-toplevel)"
# Edit terraform/envs/ref/terraform.tfvars to:
#   hostname        = "boutique-ecs.biroltilki.art"
#   route53_zone_id = ""
grep -E 'hostname|route53' terraform/envs/ref/terraform.tfvars
```

#### Manual — this reference uses Path B (Namecheap)

| Path | Your case |
|------|-----------|
| **B — Namecheap** | Apex `biroltilki.art` is registered/DNS at Namecheap → set `route53_zone_id = ""` |
| **A — Route53 in-account** | Not used here unless you later move the zone into this AWS account |

Confirm tfvars:

```hcl
hostname        = "boutique-ecs.biroltilki.art"
route53_zone_id = ""
```

### Step 2 — Plan and apply ALB + ACM

| | |
|--|--|
| **Goal** | Create ALB, listeners, cert, target group |
| **Why** | Edge path for FR-01 |
| **Commands** | See below |
| **Expected** | Apply OK; ALB DNS printed |
| **Validation** | `aws elbv2 describe-load-balancers` shows active |

```bash
cd terraform/envs/ref
terraform init -input=false -backend-config=../../backend.hcl
terraform plan -input=false -out=tfplan
terraform apply -input=false tfplan
terraform output alb_dns_name
terraform output hostname
terraform output acm_certificate_arn
cd ../../..
```

Terraform creates the ALB, target groups, and ACM certificate. On **Path B (Namecheap)**:

1. First apply on Path B should use **HTTP → frontend TG** (so ECS can register) and **not** create HTTPS yet — set `enable_https_listener = false` in your local `terraform.tfvars` even if `terraform.tfvars.example` shows `true` (live ref).
2. You add ACM validation CNAMEs in Namecheap until ACM is **Issued**.
3. Set `enable_https_listener = true` in `terraform.tfvars` and apply again → HTTPS listener + HTTP→HTTPS redirect.

#### Manual — Path B ACM DNS validation (Namecheap)

Do this after the ACM certificate exists (after the first ALB apply). Apply does **not** wait for you.

1. AWS Console → region **Europe (Frankfurt)** → **Certificate Manager**.
2. Open the certificate for `boutique-ecs.biroltilki.art` (status **Pending validation**).
3. Under **Domains**, copy **CNAME name** and **CNAME value** (exact).
4. [Namecheap](https://www.namecheap.com/) → **Domain List** → `biroltilki.art` → **Manage** → **Advanced DNS**.
5. **Add new record**:
   - Type: **CNAME Record**
   - Host: ACM name with `.biroltilki.art` removed (example: `_abc.boutique-ecs.biroltilki.art` → Host `_abc.boutique-ecs`)
   - Value: ACM CNAME value (often `….acm-validations.aws.` — try with/without trailing dot if validation sticks)
   - TTL: Automatic
6. Save. Wait for ACM → **Issued** (can take a few minutes to ~1 hour).
7. Capture **O04** → `assets/images/proof-o04-acm-issued.png`.
8. In `terraform/envs/ref/terraform.tfvars` set `enable_https_listener = true`, then `terraform apply` again.

#### Manual — Path B storefront hostname → ALB (Namecheap)

After apply, get the ALB DNS name:

```bash
terraform -chdir=terraform/envs/ref output -raw alb_dns_name
```

1. Namecheap → **Domain List** → `biroltilki.art` → **Manage** → **Advanced DNS**.
2. **Add new record**:
   - Type: **CNAME Record**
   - Host: `boutique-ecs` (this makes `boutique-ecs.biroltilki.art`)
   - Value: the ALB DNS name from the output (e.g. `….eu-central-1.elb.amazonaws.com`) — **no** `https://`
   - TTL: Automatic
3. Do **not** use a random A-record IP for the storefront.
4. Wait for propagation, then continue Step 3 (`curl` / browser may still return 502 until topic 07 — TLS should work once ACM is Issued).

#### Manual — Path A (not used for this build)

Path A (Route53 zone ID in tfvars) is documented only if you later move `biroltilki.art` into this AWS account. Current decision: Namecheap Path B.

### Step 3 — Verify listeners and cert

| | |
|--|--|
| **Goal** | HTTP redirects; cert issued (or validation pending documented) |
| **Why** | Catch stuck ACM early |
| **Commands** | See below |
| **Expected** | Listener 443 present; ACM Issued when DNS done |
| **Validation** | `edge: OK` or documented pending |

```bash
ALB_ARN=$(terraform -chdir=terraform/envs/ref output -raw acm_certificate_arn)
aws acm describe-certificate --certificate-arn "$ALB_ARN" --region eu-central-1 \
  --query 'Certificate.Status' --output text

# Optional: HTTP redirect check against ALB DNS (may be 301)
ALB_DNS=$(terraform -chdir=terraform/envs/ref output -raw alb_dns_name)
curl -sI "http://${ALB_DNS}/" | head -n 5

echo "edge: OK"
```

Capture **O04** when Status is `ISSUED`.

#### Manual — Console edge check

1. **EC2** → **Load Balancers** → select the boutique ALB → **Listeners** → 80 redirects; 443 forwards to the frontend target group.
2. **EC2** → **Target groups** → frontend TG → Targets may be **empty/unhealthy** until topic 07 (expected).
3. ACM certificate **Issued** before you depend on browser HTTPS proofs.

### Step 4 — Topic 05 gate checklist

| | |
|--|--|
| **Goal** | PASS before secrets / services |
| **Why** | Clear handoff |
| **Commands** | Checklist |
| **Expected** | ALB + outputs present |
| **Validation** | Continue only if PASS (ACM may still be pending if manual DNS) |

```bash
test -n "$(terraform -chdir=terraform/envs/ref output -raw alb_dns_name 2>/dev/null)" && echo "alb: PASS" || echo "alb: FAIL"
test -n "$(terraform -chdir=terraform/envs/ref output -raw frontend_target_group_arn 2>/dev/null)" && echo "tg: PASS" || echo "tg: FAIL"
test -n "$(terraform -chdir=terraform/envs/ref output -raw hostname 2>/dev/null)" && echo "hostname: PASS" || echo "hostname: FAIL"
```

**P02** (browser HTTPS 200) waits until frontend is healthy in topic 07.

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| ACM stuck `PENDING_VALIDATION` | Namecheap Host/Value mismatch | Re-copy ACM CNAME exactly; check Host is relative under `biroltilki.art` |
| HTTPS handshake fail | Cert not issued yet | Wait / fix Namecheap validation CNAME |
| 502 on HTTPS | No healthy targets yet | Expected until topic 07 |
| NXDOMAIN on boutique-ecs | Storefront CNAME missing | Add Host `boutique-ecs` → ALB DNS in Namecheap Advanced DNS |

## Fail modes

| If skipped | Later impact |
|------------|--------------|
| No HTTPS edge | Cannot prove FR-01 storefront path |
| Wrong zone / hostname | Cert never issues; alias points nowhere |

## Security

- Internet `0.0.0.0/0` on 80/443 is intentional for a public storefront demo.
- Backend services stay private; only the ALB SG is public.
- Prefer DNS-validated ACM in-account; do not upload private keys to the repo.

## Next step

When topic 05 checklist is **PASS** (ACM Issued preferred), go to [06 — Secrets](06-secrets.md).

---

### Topic 05 delivery record

| Path | Status |
|------|--------|
| `docs/guides/setup/05-alb-dns-tls.md` | created |
| `terraform/modules/alb/*` | created |
| `terraform/envs/ref` wired to `module.alb` | updated |
| tfvars example hostname / zone | updated |

**Missing files for topic 05: NONE**
ALB, ACM, and HTTPS apply ran in the live `ref` window (Namecheap Path B).

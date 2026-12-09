# 07 — Boutique core services

## Purpose

Run the Boutique **core path** on Fargate with Service Connect: frontend, productcatalog, cart, checkout, redis-cart. Attach frontend to the ALB target group.

## When to use

After [06 — Secrets](06-secrets.md). Before [08 — CI build-scan-push](08-ci-build-scan-push.md).

## Prerequisites

| Need | Notes |
|------|--------|
| Topics 04–06 | VPC, cluster, ECR, ALB, roles applied |
| ACM | Prefer **Issued** so HTTPS works for proof |
| Images | Google Artifact Registry anonymous pulls are **denied** — bootstrap by building from GitHub into ECR (same pattern as Boutique EKS) |

## Context

Service Connect provides discovery ([ADR-0003](../../adr/0003-service-connect.md)). Topic 07 bootstraps by **building Online Boutique from the GitHub release tag** and pushing to ECR, then pointing `image_*` at those URIs. Topic 08 later adds Trivy + immutable digest discipline via Actions.

**Important — ECS services are created by Terraform**, not by “Create service” in the Console. After apply, use Console to verify health and capture **P03**.

**Honesty:** Online Boutique **v0.10.5 frontend panics** unless `CURRENCY_SERVICE_ADDR`, `RECOMMENDATION_SERVICE_ADDR`, `SHIPPING_SERVICE_ADDR`, `AD_SERVICE_ADDR`, and `SHOPPING_ASSISTANT_SERVICE_ADDR` are set, and it dials those gRPC targets at startup. Checkout also needs currency/shipping/payment/email. This topic therefore deploys those services (assistant env only; assistant workload optional).

**Proof reminders** (save under `assets/images/`; full list in [topic 13](13-readiness-proof.md))
- **P03** — ECS services + Service Connect / Cloud Map
- **P02** — HTTPS storefront 200 (when targets healthy)
- **P04** — add-to-cart (or checkout if it works)
- **O03** — execution vs task roles (if not captured in topic 06)
- **O04** — ACM Issued (if not captured in topic 05)

## Steps

### Step 1 — Review service wiring and image pins

| | |
|--|--|
| **Goal** | Confirm `boutique.tf` + `services/images.yaml` |
| **Why** | Wrong tags fail task starts |
| **Commands** | See below |
| **Expected** | Files present; tags look current |
| **Validation** | `pins: OK` |

```bash
cd "$(git rev-parse --show-toplevel)"
test -f terraform/envs/ref/boutique.tf
test -f terraform/modules/ecs_service/main.tf
test -f services/images.yaml
echo "pins: OK — confirm upstream tags before apply (TBD look up if unsure)"
```

### Step 2 — Bootstrap images into ECR (build from GitHub)

| | |
|--|--|
| **Goal** | Push core images to ECR (Artifact Registry public pulls fail with 403) |
| **Why** | Fargate must pull from a registry it can reach |
| **Commands** | See below |
| **Expected** | Four Boutique images + redis-cart in ECR |
| **Validation** | `aws ecr describe-images` shows digests |

ECR tags are **IMMUTABLE** in this stack — use a fresh tag (e.g. `v0.10.5-src`) if you re-run.
Pin **v0.10.5** (same as AKS/GKE; you already validated that release).

```bash
cd "$(git rev-parse --show-toplevel)"
export AWS_REGION=eu-central-1
export ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
export REGISTRY="${ACCOUNT}.dkr.ecr.${AWS_REGION}.amazonaws.com"
export NAME_PREFIX=boutique-ecs-fargate
export TAG=v0.10.5
export IMAGE_TAG="${TAG}-src"
export PLATFORM=linux/amd64
export WORKDIR="/tmp/microservices-demo-${TAG}"

aws ecr get-login-password --region "$AWS_REGION" \
  | docker login --username AWS --password-stdin "$REGISTRY"

if [ ! -d "$WORKDIR/.git" ]; then
  rm -rf "$WORKDIR"
  git clone --depth 1 --branch "$TAG" \
    https://github.com/GoogleCloudPlatform/microservices-demo.git "$WORKDIR"
fi

mkdir -p /tmp/boutique-ecs-digests
: > /tmp/boutique-ecs-digests/digests.txt

while IFS='|' read -r svc ctx; do
  [ -z "$svc" ] && continue
  dst="${REGISTRY}/${NAME_PREFIX}/${svc}"
  docker build --platform "$PLATFORM" -t "${dst}:${IMAGE_TAG}" "${WORKDIR}/${ctx}"
  docker push "${dst}:${IMAGE_TAG}"
  dig=$(aws ecr describe-images --repository-name "${NAME_PREFIX}/${svc}" \
    --image-ids imageTag="${IMAGE_TAG}" --region "$AWS_REGION" \
    --query 'imageDetails[0].imageDigest' --output text)
  echo "${svc}=${dig}" | tee -a /tmp/boutique-ecs-digests/digests.txt
done <<'SERVICES'
frontend|src/frontend
productcatalog|src/productcatalogservice
cart|src/cartservice/src
checkout|src/checkoutservice
SERVICES

docker pull --platform "$PLATFORM" public.ecr.aws/docker/library/redis:alpine
docker tag public.ecr.aws/docker/library/redis:alpine \
  "${REGISTRY}/${NAME_PREFIX}/redis-cart:${IMAGE_TAG}"
docker push "${REGISTRY}/${NAME_PREFIX}/redis-cart:${IMAGE_TAG}"
dig=$(aws ecr describe-images --repository-name "${NAME_PREFIX}/redis-cart" \
  --image-ids imageTag="${IMAGE_TAG}" --region "$AWS_REGION" \
  --query 'imageDetails[0].imageDigest' --output text)
echo "redis-cart=${dig}" | tee -a /tmp/boutique-ecs-digests/digests.txt
cat /tmp/boutique-ecs-digests/digests.txt
```

Then set `image_*` in `terraform/envs/ref/terraform.tfvars` to the ECR URIs (tag or `@sha256:…`). Example with tag:

```hcl
image_frontend       = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/frontend:v0.10.5-src"
image_productcatalog = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/productcatalog:v0.10.5-src"
image_cart           = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/cart:v0.10.5-src"
image_checkout       = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/checkout:v0.10.5-src"
image_redis_cart     = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/redis-cart:v0.10.5-src"
```

Capture **P06** when digests are visible in ECR Console.

### Step 3 — Plan and apply Boutique services

| | |
|--|--|
| **Goal** | Create/update namespace, SG, five services on ECR images |
| **Why** | FR-01 / FR-02 core path |
| **Commands** | See below |
| **Expected** | Services reach RUNNING |
| **Validation** | `aws ecs describe-services` stable |

```bash
cd terraform/envs/ref
terraform init -input=false -backend-config=../../backend.hcl
terraform plan -input=false -out=tfplan
terraform apply -input=false tfplan
cd ../../..

CLUSTER=$(terraform -chdir=terraform/envs/ref output -raw ecs_cluster_name)
aws ecs list-services --cluster "$CLUSTER" --region eu-central-1
```

### Step 4 — Verify Service Connect and targets

| | |
|--|--|
| **Goal** | SC namespace + ALB targets healthy |
| **Why** | Discovery + edge proof |
| **Commands** | See below |
| **Expected** | Namespace ARN; healthy host count ≥ 1 |
| **Validation** | Capture **P03** |

```bash
terraform -chdir=terraform/envs/ref output service_connect_namespace_arn
TG=$(terraform -chdir=terraform/envs/ref output -raw frontend_target_group_arn)
aws elbv2 describe-target-health --target-group-arn "$TG" --region eu-central-1
```

#### Manual — Console verification (ECS + Service Connect)

1. Console → **ECS** → **Clusters** → `boutique-ecs-fargate-ref`.
2. **Services** tab → confirm five services (frontend, productcatalog, cart, checkout, redis-cart) → **Running count** = 1 (or your desired count).
3. Open **frontend** → **Configuration and networking** / **Service Connect** (label varies) → confirm Service Connect is enabled and the namespace matches your Cloud Map / SC namespace.
4. Optional: **Cloud Map** → Namespaces → open the boutique namespace → see registered services.
5. **EC2** → **Target groups** → frontend TG → targets **healthy**.
6. Capture **P03** → `assets/images/proof-03-ecs-service-connect.png`.

### Step 5 — Browser happy path

| | |
|--|--|
| **Goal** | Storefront loads; add-to-cart works |
| **Why** | FR-01 path proof |
| **Commands** | Browser / curl |
| **Expected** | HTTPS 200; cart updates |
| **Validation** | Capture **P02**, **P04** |

```bash
HOST=$(terraform -chdir=terraform/envs/ref output -raw hostname)
curl -sI "https://${HOST}/" | head -n 5
# Then open https://$HOST in a browser — browse + add to cart
```

#### Manual — browser proof

1. Open `https://<hostname>/` (from `terraform output hostname`).
2. Confirm the Online Boutique homepage loads (HTTPS, no cert warning once ACM + DNS are correct).
3. Capture **P02** → `assets/images/proof-02-https-storefront.png` (include the URL bar).
4. Browse a product → **Add to cart** → open cart → capture **P04** → `assets/images/proof-04-checkout.png` (cart is enough if full checkout fails without Phase 2b services).

### Step 6 — Topic 07 gate checklist

| | |
|--|--|
| **Goal** | PASS before CI image pipeline |
| **Why** | Clear handoff |
| **Commands** | Checklist |
| **Expected** | Services running; edge reachable |
| **Validation** | Continue only if PASS |

```bash
CLUSTER=$(terraform -chdir=terraform/envs/ref output -raw ecs_cluster_name)
aws ecs describe-services --cluster "$CLUSTER" --region eu-central-1 \
  --services \
    "$(terraform -chdir=terraform/envs/ref output -raw frontend_service_name)" \
  --query 'services[0].runningCount' --output text
```

Expect `1` (or desired count). Check other services in Console if needed.

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| Tasks stop / CannotPullContainer | `us-docker.pkg.dev` 403 or bad URI | Build from GitHub → ECR (Step 2); pin `image_*` |
| Homepage 500 / gRPC `protocol error` | Service Connect `appProtocol=http` on gRPC ports | Set `app_protocol = "grpc"`; **recreate** services (SC protocol is immutable) |
| SC update error `applicationProtocol` cannot be changed | In-place UpdateService | Module replaces the ECS service when `app_protocol` changes |
| Target unhealthy | Port / health path | Frontend 8080; check logs |
| Cart fails | Redis DNS | Confirm SC name `redis-cart:6379` |
| Checkout errors | Missing Boutique deps | Expected without Phase 2b — validate cart first |

## Fail modes

| If skipped | Later impact |
|------------|--------------|
| No SC wiring | Manual host hacks; breaks ADR-0003 story |
| Stay on public tags forever | Weak digest discipline — fix in topic 08 |

## Security

- Tasks in private subnets; only ALB is public.
- Redis is passwordless on the private SC network in Phase 1 — tighten with Secrets Manager when you enable `requirepass`.
- Do not commit live env files with secrets.

## Next step

When topic 07 checklist is **PASS**, go to [08 — CI build-scan-push](08-ci-build-scan-push.md).

---

### Delivery report (Phase B — topic 07)

| Path | Status |
|------|--------|
| `docs/guides/setup/07-boutique-core-services.md` | created |
| `terraform/modules/ecs_service/*` | created |
| `terraform/envs/ref/boutique.tf` | created |
| `services/images.yaml` | created |
| image variables on `envs/ref` | created |

**Missing files for topic 07: NONE**
**Apply** is Phase C — not run in this authoring step.

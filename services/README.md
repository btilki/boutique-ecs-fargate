# Services

Boutique workload inputs for ECS Fargate (image pins + task/service settings). This replaces `gitops/apps` + Helm `charts/` from the Kubernetes Boutique siblings.

| Path | Job |
|------|-----|
| `images.yaml` | Image pins (public bootstrap → ECR digests after topic 08) |
| `<service>/` | Optional per-service notes / overrides |

Core path: `frontend`, `productcatalog`, `cart`, `checkout`, `redis-cart`.

Terraform wires services in `terraform/envs/ref/boutique.tf` (topic 07).

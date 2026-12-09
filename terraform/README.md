# Terraform

AWS foundation for the boutique-ecs-fargate reference (`eu-central-1`, env `ref`).

| Path | Job |
|------|-----|
| `modules/` | Reusable modules (vpc, ecr, ecs_*, alb, iam_github_oidc, secrets) |
| `envs/ref/` | Single reference environment root |
| `backend.hcl.example` | Remote state example (topic 03) |

Do not apply from this README. Follow [`docs/guides/setup/`](../docs/guides/setup/).

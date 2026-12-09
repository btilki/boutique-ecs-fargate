# GitHub Actions

| Workflow | Job |
|----------|-----|
| `ci-terraform.yml` | fmt, validate, Checkov |
| `build-scan-push.yml` | Mirror → Trivy → ECR (OIDC push role) |
| `deploy.yml` | Rolling OIDC deploy (topic 09) |
| `destroy.yml` | Topic 14 |

Repository variables (from Terraform outputs):

| Variable | Output |
|----------|--------|
| `AWS_ROLE_GHA_PUSH_ARN` | `gha_push_role_arn` |
| `AWS_ROLE_GHA_DEPLOY_ARN` | `gha_deploy_role_arn` |

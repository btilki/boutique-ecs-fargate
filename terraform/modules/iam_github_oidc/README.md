# Module: iam_github_oidc

Purpose: GitHub Actions OIDC provider + **push** / **deploy** / **destroy** roles (no static keys).

| Role | Intent |
|------|--------|
| push | ECR push for build-scan-push |
| deploy | ECS task definition / service update (stub → tighten in topic 09) |
| destroy | Manual teardown only (`destroy.yml` confirm=`destroy-ref`); wide service list for full TF destroy — not org-SCP tight |

Pin `github_org`, `github_repo`, and `github_branch` in tfvars.
For immutable OIDC subjects (default on new GitHub repos), also set `github_owner_id` and `github_repository_id`.

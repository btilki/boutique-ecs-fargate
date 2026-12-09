# Terraform / policy checks

Local wrappers used by topic 12 and CI.

```bash
# From repo root
terraform -chdir=terraform/envs/ref init -backend=false
terraform -chdir=terraform/envs/ref validate
terraform fmt -check -recursive terraform

# Checkov (requires checkov installed locally or use ci-terraform workflow)
checkov -d terraform --config-file .checkov.yaml
```

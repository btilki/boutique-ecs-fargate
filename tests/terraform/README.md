# Terraform / policy checks

Local wrappers used by topic 12 and CI. Preferred entry point:

```bash
make tf-validate
# → scripts/tf-validate.sh (fmt -check + init -backend=false + validate)
```

Manual equivalents:

```bash
# From repo root
terraform fmt -check -recursive terraform
terraform -chdir=terraform/envs/ref init -backend=false
terraform -chdir=terraform/envs/ref validate

# Checkov (requires checkov installed locally or use ci-terraform workflow)
checkov -d terraform --config-file .checkov.yaml
```

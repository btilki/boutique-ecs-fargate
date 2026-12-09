#!/usr/bin/env bash
# Local Terraform hygiene for envs/ref — no remote backend, no apply.
# Used by: make tf-validate · tests/terraform/README.md
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "==> terraform fmt -check (recursive)"
terraform fmt -check -recursive terraform

echo "==> terraform init -backend=false + validate (envs/ref)"
terraform -chdir=terraform/envs/ref init -backend=false -input=false >/dev/null
terraform -chdir=terraform/envs/ref validate

echo "tf-validate: OK"

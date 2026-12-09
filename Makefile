# Makefile — validation helpers only.
# Does NOT install CLIs, apply Terraform, or deploy to ECS.
# Setup authority: docs/guides/setup/ (topics 01–14).

.PHONY: help lint docs-check tf-validate checkov test

help:
	@echo "Targets:"
	@echo "  make help        - this list"
	@echo "  make lint        - doc spines + terraform fmt -check when .tf exist"
	@echo "  make docs-check  - verify docs tree, authored setup topics, ADRs"
	@echo "  make tf-validate - fmt -check + init -backend=false + validate (envs/ref)"
	@echo "  make checkov     - Checkov on terraform/ (.checkov.yaml)"
	@echo "  make test        - lint + docs-check + tf-validate (cheap suite)"

lint:
	@echo "==> doc spines"
	@test -f README.md
	@test -f LICENSE
	@test -f docs/architecture.md
	@test -f docs/security.md
	@test -f docs/operations.md
	@test -f docs/guides/getting-started.md
	@test -f docs/guides/deployment.md
	@test -f docs/guides/implementation-plan.md
	@test -f docs/guides/setup/README.md
	@echo "==> terraform fmt -check on *.tf only (skip local *.tfvars)"
	@n=$$(find terraform -name '*.tf' -not -path '*/.terraform/*' 2>/dev/null | wc -l | tr -d ' '); \
	if [ "$$n" -eq 0 ]; then \
		echo "No .tf files — skip fmt"; \
	else \
		find terraform -name '*.tf' -not -path '*/.terraform/*' -exec terraform fmt -check {} \; ; \
	fi
	@echo "lint: OK"

docs-check:
	@echo "==> root + pillars"
	@test -f README.md
	@test -f LICENSE
	@test -f docs/architecture.md
	@test -f docs/security.md
	@test -f docs/operations.md
	@echo "==> guides"
	@test -f docs/guides/getting-started.md
	@test -f docs/guides/deployment.md
	@test -f docs/guides/implementation-plan.md
	@test -f docs/guides/setup/README.md
	@test -f docs/guides/setup/01-prerequisites.md
	@test -f docs/guides/setup/02-repo-foundation.md
	@test -f docs/guides/setup/03-remote-state.md
	@test -f docs/guides/setup/04-network-ecs-ecr-iam.md
	@test -f docs/guides/setup/05-alb-dns-tls.md
	@test -f docs/guides/setup/06-secrets.md
	@test -f docs/guides/setup/07-boutique-core-services.md
	@test -f docs/guides/setup/08-ci-build-scan-push.md
	@test -f .github/workflows/ci-terraform.yml
	@test -f .github/workflows/build-scan-push.yml
	@test -f .github/workflows/deploy.yml
	@test -f docs/guides/setup/09-ci-deploy.md
	@test -f docs/guides/setup/10-blue-green.md
	@test -f docs/guides/setup/11-observability.md
	@test -f docs/guides/setup/12-hardening.md
	@test -f docs/guides/setup/13-readiness-proof.md
	@test -f docs/guides/setup/14-teardown.md
	@test -f assets/images/boutique-ecs-fargate-platform-map.png
	@test -f docs/runbooks/rollback-blue-green.md
	@test -f docs/runbooks/teardown.md
	@test -f .github/workflows/destroy.yml
	@test -f assets/images/architecture-overview.png
	@test -f .checkov.yaml
	@test -f tests/terraform/README.md
	@test -f terraform/modules/observability/main.tf
	@test -f terraform/envs/ref/observability.tf
	@test -f terraform/modules/alb/main.tf
	@test -f terraform/modules/secrets/main.tf
	@test -f terraform/modules/ecs_service/main.tf
	@test -f terraform/envs/ref/boutique.tf
	@test -f services/images.yaml
	@test -f terraform/backend.hcl.example
	@test -f terraform/envs/ref/backend.tf
	@test -f terraform/envs/ref/versions.tf
	@test -f terraform/envs/ref/main.tf
	@test -f terraform/modules/vpc/main.tf
	@test -f terraform/modules/ecr/main.tf
	@test -f terraform/modules/ecs_cluster/main.tf
	@test -f terraform/modules/iam_github_oidc/main.tf
	@echo "==> ADRs"
	@test -f docs/adr/README.md
	@test -f docs/adr/0001-fargate-not-ec2.md
	@test -f docs/adr/0002-ci-deploys-unlike-eks-gitops.md
	@test -f docs/adr/0003-service-connect.md
	@test -f docs/adr/0004-blue-green-native-vs-codedeploy.md
	@echo "==> layout dirs"
	@test -d terraform/modules
	@test -d terraform/envs/ref
	@test -d services
	@test -d .github/workflows
	@echo "docs-check: OK (setup 03–14 added as topics are authored)"

tf-validate:
	@bash scripts/tf-validate.sh

checkov:
	@command -v checkov >/dev/null || { echo "checkov not installed — use ci-terraform workflow"; exit 1; }
	checkov -d terraform --config-file .checkov.yaml

test:
	@$(MAKE) lint
	@$(MAKE) docs-check
	@$(MAKE) tf-validate
	@echo "test: OK (cheap suite; run make checkov separately or via CI)"

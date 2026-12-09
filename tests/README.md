# Tests

Risk-based checks for the boutique-ecs-fargate **reference** (closed path torn down). Prefer cheap local/CI gates; do not invent live smoke while `ref` is destroyed.

## Mode

**Feature-delta** (current): validate wrappers from Feature FC (`make tf-validate`).
**Milestone regress** (same commands): cheap suite after M1–M6 without rebuilding AWS.

## Risk list (blast radius)

| Risk | If unchecked | Severity |
|------|--------------|----------|
| Invalid Terraform / fmt drift | Rebuild or PR apply fails late | High |
| Policy regressions (IAM, public SG, encryption) | Weak controls re-enter `ref` | High |
| Broken docs / setup tree | Operators cannot rebuild from Git | Medium |
| Workflow YAML / image pin mistakes | CI deploy or scan gates break | Medium |
| Live storefront / checkout regressions | Only visible with a paid `ref` window | High (deferred) |

## Map (what this repo can run)

| Layer | Artifact / command | When |
|-------|--------------------|------|
| Docs / layout | `make docs-check` | Every PR touching docs or layout |
| Lint | `make lint` | Local + pre-commit path |
| IaC validate | `make tf-validate` → `scripts/tf-validate.sh` | Local; mirrors `ci-terraform` fmt/validate |
| Policy (IaC) | `make checkov` or Actions `ci-terraform` Checkov job | Local if Checkov installed; always in CI |
| Contract (workflow) | Actions: `ci-terraform`, `build-scan-push`, `deploy` | On path filters / dispatch — needs AWS/OIDC for deploy |
| Smoke / e2e | HTTPS storefront, cart/checkout, blue/green | **Not runnable** until a future rebuild of `ref` |

## Exact commands

```bash
# Cheap local suite (Feature-delta / milestone regress)
make test

# Pieces
make lint
make docs-check
make tf-validate
make checkov          # optional locally; required in ci-terraform

# CI (no fake badges — open Actions for the run)
# - ci-terraform.yml → fmt + validate + Checkov on terraform/**
# - build-scan-push.yml → Trivy + ECR (needs OIDC push role)
# - deploy.yml → rolling/BG (needs live cluster — skip while torn down)
```

## Pass / fail

| Check | Pass | How to read failure |
|-------|------|---------------------|
| `make lint` | `lint: OK` | Missing spine file or `terraform fmt -check` on a `.tf` |
| `make docs-check` | `docs-check: OK` | Missing setup topic, ADR, or workflow file |
| `make tf-validate` | `tf-validate: OK` | Fmt drift or `terraform validate` error in `envs/ref` |
| `make checkov` | exit 0 | New finding — fix or document skip in `.checkov.yaml` |
| Live smoke | N/A while torn down | Rebuild via `docs/guides/setup/` then topic 13 checklist |

## Gaps (honest)

- No unit tests for application code (upstream Boutique images; this repo pins and runs them).
- No automated browser e2e; proof is screenshot-based while live.
- `deploy` / storefront smoke require a rebuilt `ref` — out of scope for this testing gate.
- Cosign / ADOT / ElastiCache remain optional open questions — no tests invented for them.

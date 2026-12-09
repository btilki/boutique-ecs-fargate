# Documentation — boutique-ecs-fargate

This folder describes what the closed reference builds and how to rebuild it. Controls and out-of-scope items: [`security.md`](security.md).

If this index disagrees with [`guides/setup/`](guides/setup/README.md) on bootstrap steps, the **setup guide wins**.

## Where to start

| I want to… | Read |
|------------|------|
| Skim | [`../README.md`](../README.md) → [`architecture.md`](architecture.md) → [`security.md`](security.md) → [`operations.md`](operations.md) |
| Rebuild | [`guides/getting-started.md`](guides/getting-started.md) · [`guides/setup/`](guides/setup/README.md) (topics 01–14) |
| Deploy | [`guides/deployment.md`](guides/deployment.md) |
| Day-2 ops | [`operations.md`](operations.md) · [`runbooks/`](runbooks/README.md) |
| Decisions | [`adr/`](adr/README.md) |
| Proof shots | `assets/images/` · setup topic [13](guides/setup/13-readiness-proof.md) |
| Local checks | `make test` · `make checkov` · [`../tests/README.md`](../tests/README.md) |

## Documentation catalog

| Title | Path | Audience | Status |
|-------|------|----------|--------|
| Architecture | `docs/architecture.md` | builder / operator | current |
| Security | `docs/security.md` | operator / maintainer | current |
| Operations | `docs/operations.md` | operator | current |
| ADR index + 0001…0004 | `docs/adr/` | builder | current |
| Getting started | `docs/guides/getting-started.md` | beginner | current |
| Deployment | `docs/guides/deployment.md` | builder / operator | current |
| Implementation plan | `docs/guides/implementation-plan.md` | builder | current (phases 1–10 done, torn down) |
| Setup catalog + topics 01–14 | `docs/guides/setup/**` | builder | current |
| Runbooks | `docs/runbooks/` | operator | current |
| Project README | `README.md` | beginner | current (**reference (torn down)**) |
| Tests | `tests/README.md` | builder | current |

Sister platforms: [boutique-eks-gitops](https://github.com/btilki/boutique-eks-gitops) · [boutique-aks-devsecops](https://github.com/btilki/boutique-aks-devsecops) · [boutique-gke-sre](https://github.com/btilki/boutique-gke-sre)

## Gap analysis

| Gap | Action |
|-----|--------|
| Open Qs: € ceiling, cosign, NAT vs endpoints | Leave open; do not invent |
| Optional FR-10 (ADOT / ElastiCache) | Deferred — outside closed path |
| Live smoke while torn down | Rebuild via setup 01–14 when needed |

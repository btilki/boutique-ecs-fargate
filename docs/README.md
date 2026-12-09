# Documentation — boutique-ecs-fargate

This folder describes what the closed reference builds and how to rebuild it. Controls and out-of-scope items: [`security.md`](security.md).

If this index disagrees with [`guides/setup/`](guides/setup/README.md) on bootstrap steps, the **setup guide wins**.

## Where to start

| I want to… | Read |
|------------|------|
| Skim | [`../README.md`](../README.md) → [`architecture.md`](architecture.md) → [`operations.md`](operations.md) |
| Rebuild | [`guides/getting-started.md`](guides/getting-started.md) · [`guides/setup/`](guides/setup/README.md) (topics 01–14) |
| Deploy / release | [`guides/deployment.md`](guides/deployment.md) · [`guides/release.md`](guides/release.md) |
| Day-2 ops | [`operations.md`](operations.md) · [`runbooks/`](runbooks/README.md) |
| Decisions | [`adr/`](adr/README.md) |
| Proof shots | [`proof-screenshots-checklist.md`](proof-screenshots-checklist.md) · `assets/images/` |
| Local checks | `make test` · `make checkov` · [`../tests/README.md`](../tests/README.md) |

## Documentation catalog

| Title | Path | Audience | Status |
|-------|------|----------|--------|
| Docs index | `docs/README.md` | beginner | current |
| Documentation standards | `docs/documentation-standards.md` | maintainer | current |
| Universal guide template | `docs/guides/universal-guide-template.md` | maintainer | current |
| Traceability matrix | `docs/traceability.md` | maintainer / builder | current |
| Requirements | `docs/01-requirements.md` | maintainer | current |
| Architecture | `docs/architecture.md` | builder / operator | current |
| ADR index + 0001…0004 | `docs/adr/` | builder | current |
| Implementation plan | `docs/guides/implementation-plan.md` | builder | current (phases 1–10 done, torn down) |
| Getting started | `docs/guides/getting-started.md` | beginner | current |
| Deployment | `docs/guides/deployment.md` | builder / operator | current |
| Release | `docs/guides/release.md` | builder | current |
| Release checklist | `docs/guides/release-checklist.md` | builder | current |
| Security | `docs/security.md` | operator / maintainer | current |
| Security FC review | `docs/security-fc-review.md` | maintainer | current |
| Code review FC | `docs/code-review-fc.md` | maintainer | current |
| Documentation review FC | `docs/documentation-review-fc.md` | maintainer | current |
| Repository quality PF | `docs/repository-quality-pf.md` | maintainer | current |
| Operations | `docs/operations.md` | operator | current |
| Runbooks | `docs/runbooks/` | operator | current |
| Setup catalog + topics 01–14 | `docs/guides/setup/**` | builder | current |
| Proof checklist | `docs/proof-screenshots-checklist.md` | builder | current (P01–P08 + O01–O04 Done) |
| Project README | `README.md` | beginner | current (**reference (torn down)**) |
| Tests | `tests/README.md` | builder | current |

Sister platforms: [boutique-eks-gitops](https://github.com/btilki/boutique-eks-gitops) · [boutique-aks-devsecops](https://github.com/btilki/boutique-aks-devsecops) · [boutique-gke-sre](https://github.com/btilki/boutique-gke-sre)

## Gap analysis

| Gap | Action |
|-----|--------|
| Open Qs: € ceiling, cosign, NAT vs endpoints | Leave open; do not invent |
| Optional FR-10 (ADOT / ElastiCache) | Deferred — outside closed path |
| Live smoke while torn down | Rebuild via setup 01–14 when needed |
| Catalog / tracker drift | Addressed in this refresh (PF must-fix) |

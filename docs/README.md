# Documentation — boutique-ecs-fargate

This folder describes what the closed reference builds and how to rebuild it. For controls and non-claims, use [`security.md`](security.md) once that pillar is filled.

If this index disagrees with [`guides/setup/`](guides/setup/README.md) on bootstrap steps, the **setup guide wins** (after Setup Phase A/B exist).

## Where to start

| I want to… | Read |
|------------|------|
| Skim | [`../README.md`](../README.md) → [`architecture.md`](architecture.md) → [`operations.md`](operations.md) |
| Rebuild | [`guides/getting-started.md`](guides/getting-started.md) · [`guides/setup/`](guides/setup/README.md) (Topics 01–14) |
| Deploy / promote | [`guides/deployment.md`](guides/deployment.md) |
| Decisions | [`adr/`](adr/README.md) |
| Proof shots | [`proof-screenshots-checklist.md`](proof-screenshots-checklist.md) · `assets/images/` |

## Documentation catalog

| Title | Path | Audience | Created in phase | Status |
|-------|------|----------|------------------|--------|
| Docs index | `docs/README.md` | beginner | Docs gate | current |
| Documentation standards | `docs/documentation-standards.md` | maintainer | Docs gate | current |
| Universal guide template | `docs/guides/universal-guide-template.md` | maintainer | Docs gate | current |
| Traceability matrix | `docs/traceability.md` | maintainer / builder | Docs gate | current |
| Architecture | `docs/architecture.md` | builder / operator | Architecture | current |
| ADR index | `docs/adr/README.md` | builder | Architecture | current |
| ADR-0001…0004 | `docs/adr/0001-*.md` … | builder | Architecture | current |
| Implementation plan | `docs/guides/implementation-plan.md` | builder | Planning | current |
| Getting started | `docs/guides/getting-started.md` | beginner | Docs gate | stub |
| Deployment | `docs/guides/deployment.md` | builder / operator | Docs gate | stub |
| Security | `docs/security.md` | operator / maintainer | Docs gate | stub |
| Operations | `docs/operations.md` | operator | Docs gate | stub |
| Runbooks index | `docs/runbooks/README.md` | operator | Docs gate | stub |
| Setup catalog + topics 01–14 | `docs/guides/setup/**` | builder | Setup A/B | **not written here** |
| Project README | `README.md` | beginner | README gate | pending |
| Requirements (pack working) | `docs/01-requirements.md` | maintainer | Project gate | working file |
| Proof checklist (working) | `docs/proof-screenshots-checklist.md` | builder | early | working file |

Sister platforms: [boutique-eks-gitops](https://github.com/btilki/boutique-eks-gitops) · [boutique-aks-devsecops](https://github.com/btilki/boutique-aks-devsecops) · [boutique-gke-sre](https://github.com/btilki/boutique-gke-sre)

## Gap analysis

| Gap | Action |
|-----|--------|
| `docs/guides/setup/**` missing | Owned by Setup Guide (Phase A catalog, Phase B bodies) — do not fill in this gate |
| `security.md` / `operations.md` stubs only | Expand after hardening / ops topics (or PF); keep series pillar names |
| Root `README.md` | Next gate: `pi-readme-prompt.md` |
| Runbook bodies (teardown, rollback) | Authored with setup topics 10 / 14 |
| Pin versions in guides | Mark `TBD (look up)` until setup; never invent |

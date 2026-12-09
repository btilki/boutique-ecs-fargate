# Repository quality (PF)

**Mode:** Full assessment + pre-public gate
**Maturity:** reference (**torn down**) — score against that, not bank-grade always-on.
**Date:** 2026-12-09

## Scorecard (1 = weak · 5 = strong for this maturity)

| Dimension | Score | Evidence |
|-----------|------:|----------|
| Architecture fit | 5 | Fargate + Service Connect + CI-deploy ADRs; series layout; single `ref` |
| Security basics | 4 | OIDC, split task roles, Trivy, Checkov, honest non-claims; Med tradeoffs documented (broad destroy, Trivyignore, redis AUTH) |
| Ops readiness | 4 | Day-2 runbooks (deploy/scale/rotate/upgrade/alarms/incident/rollback/teardown); CloudWatch-first; no SNS by design |
| Tests | 4 | `make test` / `tf-validate` / Checkov 157/0; live smoke correctly deferred while torn down |
| Docs honesty | 3 | Strong setup 01–14 + proofs; **catalog/plan tracker drift** still open from FC docs review |
| Contributor UX | 4 | README map, Makefile, pre-commit, workflows, LICENSE; `.cursor/` gitignored |
| Automation vs theater | 5 | Real OIDC deploy/destroy, digest pins, BG codified; badges match torn-down state |

**Overall:** **4 / 5** — solid closed reference; publishable after must-fix hygiene.

## Presentation vs real automation

| Looks maintained | Real |
|------------------|------|
| Maturity badge torn down | Destroy + P08 + empty cluster evidence |
| Proof set P01–P08 + O01–O04 | Captured under `assets/images/` |
| CI badges / workflows | Actions ran green during live window |
| FC/PF docs on disk | **Many still uncommitted** vs `origin/main` |

## Must-fix before calling the repo “fully polished public”

| # | Item | Why |
|---|------|-----|
| 1 | Commit + push pending FC/PF work (Makefile, scripts, tests, runbooks, release docs, FC/PF review artifacts including this scorecard) — **exclude** `tfplan-*`, secrets, pack files | GitHub otherwise lags local “complete” state |
| 2 | Refresh `docs/README.md` catalog + gap analysis (still says stubs / setup not written) | Joiner trust |
| 3 | Mark `implementation-plan.md` progress tracker 1–10 done (torn down) | Avoid “never built” read |
| 4 | Add `tfplan-*` to `.gitignore` | Stop accidental plan commits |
| 5 | Link `security-fc-review.md` from `docs/security.md`; fix topic 14 “Next step” pack wording | Small doc honesty items |

## Nice-to-have

| Item | Notes |
|------|-------|
| Fold or index FC review docs in catalog | Maintainer visibility |
| Mention `make test` in README Prerequisites | Contributor UX |
| Soften `documentation-standards.md` `.cursor/rules` paths | Public clone without Cursor |
| Optional cosign / redis `requirepass` / SNS | Stretch — contradict cheap short-lived ref if forced |
| Sync `deployment.md` / getting-started with release checklist in docs index | Catalog row |

## Not required (maturity)

- Multi-account SCPs, 24×7 paging, WAF, always-on demo
- App unit tests for upstream Boutique images
- Second environment beyond `ref`

## Disposition

Accept this scorecard + fix list → **PF complete**. Must-fix items are **follow-up commits**, not a new pack gate.

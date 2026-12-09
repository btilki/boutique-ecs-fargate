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
| Docs honesty | 4 | Strong setup 01–14 + proofs; catalog / plan tracker drift closed in PF hygiene |
| Contributor UX | 4 | README map, Makefile, pre-commit, workflows, LICENSE; `.cursor/` gitignored |
| Automation vs theater | 5 | Real OIDC deploy/destroy, digest pins, BG codified; badges match torn-down state |

**Overall:** **4 / 5** — solid closed reference; must-fix hygiene applied.

## Presentation vs real automation

| Looks maintained | Real |
|------------------|------|
| Maturity badge torn down | Destroy + P08 + empty cluster evidence |
| Proof set P01–P08 + O01–O04 | Captured under `assets/images/` |
| CI badges / workflows | Actions ran green during live window |
| FC/PF docs on disk | Committed on `main` (`13b0d34` and follow-ups) |

## Must-fix (closed)

Original must-fix from this scorecard were applied after PF accept (`13b0d34`): FC/PF artifacts pushed, docs catalog refreshed, plan tracker 1–10 ✅, `tfplan-*` ignored, security + topic 14 links fixed.

## Nice-to-have (remaining optional)

| Item | Notes |
|------|-------|
| Optional cosign / redis `requirepass` / SNS | Stretch — contradict cheap short-lived ref if forced |
| Publish a monthly € cost band when decided | Still an open question |

## Not required (maturity)

- Multi-account SCPs, 24×7 paging, WAF, always-on demo
- App unit tests for upstream Boutique images
- Second environment beyond `ref`

## Disposition

**PF complete** (Accepted). Scorecard kept as historical evidence; must-fix above are closed.

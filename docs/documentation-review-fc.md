# Documentation review (FC)

**Mode:** Repo-wide doc health + Feature-doc delta (FC artifacts).
**Audience lens:** new joiner / contributor / operator.
**Bar:** what / why / how / fail modes; setup guide wins for bootstrap.
**Disposition:** findings only — small follow-up fixes later (no mass rewrite).

## Findings

| Location | Issue | Why it hurts | Fix (follow-up) |
|----------|-------|--------------|-----------------|
| `docs/README.md` catalog | Marks security/operations/runbooks/getting-started/deployment as **stub**; README as **pending**; setup as **not written here** | Joiner thinks pillars and setup do not exist | Refresh catalog Status to **current**; note setup 01–14 authored; README current; proof checklist Done |
| `docs/README.md` Gap analysis | Still says setup missing, expand stubs, next gate is `pi-readme-prompt` | Points at gates already finished | Rewrite gap table for torn-down reference + optional open Qs (€, cosign, NAT) |
| `docs/guides/implementation-plan.md` | Progress tracker all ⬜; reading-order/pack remnants partly cleaned but tracker stale | Builders think phases never ran | Mark phases 1–10 ✅ (or note “completed then torn down”) with date |
| `docs/guides/setup/14-teardown.md` | “Next step” still describes Phase B → C bootstrap | Operator after M6 gets wrong pack direction | Point to rebuild via setup 01 or PF / Feature FC complete |
| `docs/security.md` Related | No link to `security-fc-review.md` | FC baseline findings are easy to miss | Add one Related link |
| `docs/README.md` / catalog | No rows for `security-fc-review.md`, `code-review-fc.md`, `documentation-review-fc.md`, `tests/README.md` | FC review artifacts invisible in index | Add maintainer rows (or “working / FC” status) |
| Feature docs | `make tf-validate` / `make test` not mentioned in getting-started or README | Contributors miss cheap local gates | One line under Prerequisites or Docs map |
| `docs/documentation-standards.md` | Still references `.cursor/rules/…` (local-only, gitignored) | Public readers cannot open those paths | Say “local Cursor rules if present” or drop path dependence |
| `docs/01-requirements.md` | Catalog calls it pack working file; still useful | Fine if labeled | Keep; ensure catalog says “requirements (retained)” not vague “working” only |
| Setup ownership | No evidence FC rewrote setup guides in this review chain | — | None (good) |

## Educational bar (spot check)

| Doc | what/why/how/fail | Notes |
|-----|-------------------|-------|
| Setup 05 / 08–14 | Strong | Manual + commands + fail modes |
| `architecture.md` | Strong | Flows + failure table |
| `operations.md` | Thin but clear | OK for CloudWatch-first ref |
| `tests/README.md` | Strong for FC | Honest smoke gap |

## README vs setup

Root README correctly defers rebuild to `docs/guides/setup/` and does not replace topic bodies. No major duplication bug.

## Milestone reviews gate

All planned milestones **M1–M6** are done (live path closed + torn down). After you **accept this findings list**, recommended **Next** is **`pf-operations-runbook-prompt.md`** (enter PF). Say if you instead want another Feature FC cycle first.

## Accept checklist

- [ ] Accept findings list (this file)
- [ ] Explicitly close **Milestone reviews (list)** → PF (or request another FC milestone)

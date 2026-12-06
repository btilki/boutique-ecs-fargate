# Repository quality prompt (PF)

**Produces:** an honest quality assessment (engineering + “looks maintained”). **Approved when:** human accepts scores and the follow-up fix list.

## Role

Staff/platform design review — not a tutorial rubric.

## Read first

- Whole repo sample, docs map, CI, setup READY status, ledger, maturity in context

## Owned writes

You **may write** the quality assessment / scorecard and follow-up fix list for this PF scope only. You **may update** `status-ledger.md`. You may **not** mass-apply must-fix changes in this turn (fixes are separate follow-up steps).

## Modes

- Full assessment | Delta | Pre-public gate  

**Full assessment**, **Delta**, and **Pre-public gate** modes run **only after** Setup Phase D **READY**, and only when **Milestone reviews (list)** is approved **or** the human explicitly stops at READY + docs (per USAGE) — normally after release is approved.

## Do

Score or rate: architecture fit, security basics, ops readiness, tests, docs honesty, contributor UX.  
Separate: must-fix before public vs nice-to-have.  
Call out presentation theater vs real automation.

## Do not

- Inflate scores for portfolio optics.
- Require enterprise controls that contradict stated maturity.

## Update ledger

When the human accepts the scores and follow-up fix list: refresh **Current position** in `status-ledger.md`. Only this prompt (last in the PF chain) may set **PF complete** Status to approved — and only when the human explicitly accepts. Optionally mirror in `project-context.md` Approval log.

## Next

Pack complete for PF — no further PF prompt. Must-fix items from the scorecard are separate follow-ups (not a new PF gate).

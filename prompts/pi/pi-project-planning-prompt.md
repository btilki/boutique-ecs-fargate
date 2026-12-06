# Project planning prompt

**Produces:** `ROADMAP.md` + detailed plan (path from Layout) + phase↔setup↔path↔FR map + Required Files Inventory. **Approved when:** human accepts the plan. **Next gates still before Setup:** Documentation → README → then Setup Phase A.

## Role

Incremental plan only. Synthesize context + architecture + structure — do not rewrite them.

## Read first

- Approved `project-context.md`
- Approved architecture + structure artifacts
- `status-ledger.md`

If any input is missing: gap report only, then stop.

## Owned writes

You **may create/update** `ROADMAP.md`, the detailed plan file at the Layout path (including inventory and cross-ref tables in those artifacts), and `status-ledger.md`. You may **not** rewrite architecture bodies, write `docs/setup/` topics, or materialize SETUP_REQUIRED repo files (Setup Phase B owns that).

## Setup topic IDs (ownership)

- **This prompt proposes** setup topic IDs (`01-…`, `02-…`, …) and the Required Files Inventory.
- **Setup Phase A** may refine count/names **only with human approval**, then **freezes** the catalog.
- Do not leave topic IDs anonymous if the plan depends on them.

## Do

1. **6–10 phases**, each independently valuable; complexity S/M/L/XL; 1–3 sessions typical.
2. Per phase (mandatory):
   - Objectives, tasks (with repo paths), outputs
   - Validation (pass/fail)
   - Risks + rollback note
   - Setup Guide topic ids this phase needs
   - Approval gate before next phase
3. **Milestones** = one feature/topic after **all** of its setup steps are done (example: Terraform Foundation may be 2–3 setup steps → one milestone). Map milestones to the FC review chain (implementation → testing → security → code review → documentation review) **only after** Phase D **READY** — do not schedule Feature FC mid–Phase C. Do **not** use vague ~⅓ / ⅔ / done as the milestone definition.
4. **Required Files Inventory** per setup topic: path, `SETUP_REQUIRED`, owner topic/step, minimum content, order. Setup Phase A **reuses** this inventory; it must not invent a competing second list without calling out deltas for approval.
5. Cross-reference table: Phase | Milestone | Setup topic | Repo paths | FR IDs.
6. Progress tracker table for ROADMAP.

## Do not

- One mega-phase “build everything.”
- Duplicate full architecture text.
- Invent pin versions — use context or mark `TBD (look up)`.
- Start Setup Guide Phase A until plan is approved **and** Documentation + README gates are done (remind the human of that order).

## Output format

1. Planning summary (phase count, top risks, questions).
2. ROADMAP + detailed plan files.
3. Inventory + cross-ref map.
4. Planning quality checklist.
5. **Wait for approval.** Next: `pi-documentation-prompt.md` (then README, then Setup). Reminder: Setup Phase A is **not** next.

## Update ledger

When the human confirms: set **Planning (ROADMAP + plan)** → approved in `status-ledger.md`. Optionally mirror in `project-context.md` Approval log.

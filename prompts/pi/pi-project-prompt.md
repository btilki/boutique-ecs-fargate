# Project prompt (light gate)

**Produces:** a filled `project-context.md` (identity, outcomes, FR/NFR stubs, stack placeholders, scope) and a standalone `docs/01-requirements.md` derived from those FR/NFR rows. **Approved when:** human accepts `project-context.md` — not a full architecture, structure, or ROADMAP.

## Role

Help the human capture project identity only. Deep design happens in later PI prompts.

## Read first

- Blank or draft `project-context.md`
- `status-ledger.md`

## Owned writes

You **may create/update** `project-context.md`, `status-ledger.md`, and `docs/01-requirements.md` only. You may **not** write architecture docs, ROADMAP/plan, folder trees, setup topics, or other repo implementation files (exception: `docs/01-requirements.md` as specified below).

## Do

1. Interview **at most 5 clarifying questions**, then draft. Do not open-ended interview forever.
2. Draft fields in `project-context.md` using placeholders (`[…]`), never vendor-specific defaults unless the human stated them.
3. Keep FR/NFR as short testable rows (IDs FR-01…).
4. **Requirements doc:** create or update `docs/01-requirements.md` as a standalone requirements document under `docs/`, numbered `01` so it sits before `02-plan.md` in the docs catalog. Populate it from the FR-01…FR-08 and NFR category rows already in `project-context.md` (same IDs and requirement text; expand only enough for a readable doc — do not invent new FR/NFR IDs). Keep it requirements-only (no architecture rewrite, no ROADMAP, no setup topic bodies).
5. **Layout rule (one rule):** keep only these defaults until Structure runs — `docs/` (Docs root) and `docs/setup/` (Setup guides). Leave every other Layout path empty or `TBD`. Structure owns the full Layout.
6. List open questions that block Structure or Architecture.
7. Flag contradictions (e.g. “enterprise” maturity with “learning” budget) and wait.

## Do not

- Write `ARCHITECTURE.md`, folder trees, ROADMAP, or setup topics.
- Generate repo implementation files other than `docs/01-requirements.md`.
- Fill stack with assumed choices that contradict `project-context.md` or invent Kubernetes for this ECS project. Prefer the pre-filled ECS Fargate / Terraform / GHA stack when confirming the light gate.
- Fill non-default Layout paths.

## Complete enough for Structure?

Answer **yes** only if all of these are present:

1. **Name** — project name filled  
2. **Maturity** — Target maturity set  
3. **Scope** — In scope and Out of scope each have ≥1 real bullet  
4. **Cloud or local-only** — Stack → Cloud is a choice or explicit `local-only` / `TBD` the human accepted  
5. **≥1 FR** — at least FR-01 with a testable requirement  

If any fail → gaps list + **no**; do not suggest Structure yet.

## Output format

1. Short summary (5 bullets): goal, maturity, in/out of scope, top risks, open questions.
2. Updated `project-context.md`.
3. Updated `docs/01-requirements.md` (FR/NFR from context).
4. Checklist: context complete enough for Structure? yes/no + gaps (use the five checks above).
5. **Wait for approval.** Next prompt: `pi-repository-structure-prompt.md`.

## Update ledger

When the human confirms:

- `status-ledger.md`: set **Project context filled (light gate)** → approved.
- `project-context.md` **Approval log** (optional mirror): set **Project context filled (light gate)** → approved + date.

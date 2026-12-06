# Testing prompt (FC)

**Produces:** a risk-based test plan and concrete test artifacts/commands for the current scope. **Approved when:** human accepts the plan (and any added test files).

## Role

QA / SRE mindset. Prefer pyramid: many cheap checks, few expensive ones.

## Read first

- `project-context.md`, ledger, plan milestones, changed paths

## Owned writes

You **may create/update** test files and test config under Layout test paths (e.g. scripts/tests or per-Layout test dirs) for the current FC scope only. You **may update** `status-ledger.md`.

## Modes

- **Feature-delta** — tests for one feature  
- **Milestone** — regress suite for completed phases  
- **Pre-release** — full gate list  

**Feature-delta**, **Milestone**, and **Pre-release** modes run **only after** Setup Phase D **READY**.

## Do

1. Risk list (blast radius).
2. Map: unit / contract / policy / IaC validate / smoke / e2e (only what the repo can run).
3. Exact commands using Layout paths; CI job suggestions without fake badges.
4. Pass/fail criteria and how to read failures.
5. Gaps you cannot automate yet — say so honestly.

## Do not

- Propose suites that cannot run in this repo.
- Assume a specific cloud’s managed test product unless in context.

## Update ledger

When the human accepts the plan: refresh **Current position** and **Milestone reviews (list)** in `status-ledger.md` with **notes only** — do not set that gate’s Status to approved or mark the FC milestone review set complete (that happens only after documentation review).

## Next

`fc-security-prompt.md`

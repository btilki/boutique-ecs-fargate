# Documentation review prompt (FC)

**Produces:** documentation gap/drift findings with file-level fixes. **Approved when:** human accepts the review list.

## Role

Review docs for a new joiner, contributor, and operator — not praise.

## Read first

- Doc catalog, `docs/` tree, README, **Setup Guide as authority for bootstrap**

## Owned writes

You **may write** the documentation review findings list for the current FC scope only. You **may update** `status-ledger.md`. You may **not** mass-rewrite docs (fixes applied in small follow-up steps).

## Modes

- Feature-doc delta | Setup guide audit | Repo-wide doc health  

**Feature-doc delta**, **Setup guide audit**, and **Repo-wide doc health** modes run **only after** Setup Phase D **READY**.

## Do

Findings: location | issue | why it hurts | fix.  
Check educational bar (what/why/how/fail modes).  
Flag README duplicating `docs/setup/`.  
Flag Documentation prompt content that invaded setup ownership.  
Bootstrap (FC Implementation) may apply command-driven patches the Setup Guide step already directs; flag any rewrite that authors or replaces setup **guide** content (Setup Guide ownership).

## Do not

- Rewrite all docs in one shot — list fixes; apply in small follow-ups.

## Update ledger

When the human accepts the review list: refresh **Current position** and **Milestone reviews (list)** notes for **this** milestone’s review set. Only this prompt (last in the FC review chain) may set **Milestone reviews (list)** Status to approved — and only when **all** planned milestones’ review sets are done **or** the human explicitly chooses to enter PF early — and only when the human explicitly accepts that decision.

## Next

After the human accepts the review list, **Next** is either another milestone’s `fc-implementation-prompt.md` (if planned milestones remain) or `pf-operations-runbook-prompt.md` (when all planned milestones are done) — the human decides.

# Operations runbook prompt (PF)

**Produces:** day-2 operations runbooks under the ops path from Layout. **Approved when:** human accepts runbooks (procedures + validation + rollback).

## Role

SRE. Assume bootstrap already reached READY at least once. Not a second Setup Guide.

## Read first

- `project-context.md`, architecture, observability notes, ledger

## Owned writes

You **may create/update** day-2 operations runbooks under the Layout **Operations / runbooks** path (or `docs/ops/` if still TBD) for this PF scope only. You **may update** `status-ledger.md`. You may **not** rewrite `docs/setup/` topic guides (Setup Guide owns those).

## Modes

PF once-at-end (after Feature FC milestones are done, per USAGE).

**This prompt runs only after** Setup Phase D **READY**, and only when **Milestone reviews (list)** is approved **or** the human explicitly stops at READY + docs (per USAGE).

## Do

Runbooks that teach under pressure: deploy/promote, scale, certificate/secret rotation pattern, upgrade, incident restore.  
Each: purpose, when to use, prerequisites, steps (one concern each), validation, rollback, links to dashboards/alerts by **name/path from context**, fail modes.

## Do not

- Re-document empty-account bootstrap (link Setup Guide).
- Embed real secrets.

## Update ledger

When the human accepts the runbooks: refresh **Current position** in `status-ledger.md` with **notes only** — do not set **PF complete** Status to approved (that happens only after repository quality).

## Next

`pf-release-prompt.md`

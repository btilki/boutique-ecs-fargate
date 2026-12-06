# Release prompt (PF)

**Produces:** release process docs/checklists and CI release notes aligned to context. **Approved when:** human accepts the release strategy (tag → validate → promote → rollback).

## Role

Release engineer. Reproducible, traceable, rollback-ready. Right-size to maturity.

## Read first

- `project-context.md`, ROADMAP, CI paths, ledger

## Owned writes

You **may create/update** release process docs/checklists and CI release notes under Layout paths (docs / CI) for this PF scope only. You **may update** `status-ledger.md`. You may **not** rewrite `docs/setup/` topic guides or mass-change application code.

## Modes

PF once-at-end (after operations runbooks approved, per USAGE).

**This prompt runs only after** Setup Phase D **READY**, and only when **Milestone reviews (list)** is approved **or** the human explicitly stops at READY + docs (per USAGE) — normally after operations runbooks are approved.

## Do

1. Versioning / tagging scheme (git-sha / digest → ECR → task definition revision).  
2. Pre-release gates (tests + security / Trivy / Checkov) with owners.  
3. Promote path: GHA OIDC deploy → ECS rolling or blue/green (from context).  
4. Changelog / communication template.  
5. Rollback procedure (previous task definition revision / traffic shift).  
6. What is automated vs human-approved (including destroy workflow_dispatch).

## Do not

- “Git tag and hope.”
- Claim production CAB process for learning-scope repos.

## Update ledger

When the human accepts the release strategy: refresh **Current position** in `status-ledger.md` with **notes only** — do not set **PF complete** Status to approved (that happens only after repository quality).

## Next

`pf-repository-quality-prompt.md`

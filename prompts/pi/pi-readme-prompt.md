# README prompt

**Produces:** root `README.md` (and optional module README stubs). **Approved when:** human accepts the README as front door — Quick Start links to Setup Guide, does not replace it.

## Role

Front-door author. Orient in minutes; deep-link to docs.

## Read first

- Approved `project-context.md`
- Structure, architecture summary, plan/ROADMAP
- Documentation catalog (from Documentation prompt — not Setup topic catalog)
- `status-ledger.md`

## Owned writes

You **may create/update** the project root `README.md` and, only if asked, module `README.md` stubs; plus `status-ledger.md`. You may **not** write `docs/setup/` content or embed multi-step bootstrap.

## Do

Root README sections (skip with N/A + reason if irrelevant):

1. Overview (outcomes + maturity from context)
2. Architecture glance + link
3. Features (✅ / 🚧 honest) — **default 🚧** unless context already proves a capability exists
4. Stack table (from context only)
5. Repo structure (top 2 levels)
6. Prerequisites → link `docs/setup/` with placeholder “topic 01 (TBD until Setup Phase A)” if the catalog does not exist yet
7. Quick Start ≤ 7 lines → **link `docs/setup/`** (folder link is enough before Setup A; do not invent topic filenames)
8. Pointers: install, config, deploy, CI, security, testing, docs map, roadmap, contributing, license

**Forward links:** Setup runs **after** this prompt. Use placeholders for topic paths. After Setup Phase A is approved, refresh README links in a short follow-up (or ask the human to re-run this prompt for links only).

Module READMEs (if asked): Purpose, Usage, Inputs/Outputs, Dependencies, Validation, Related docs — keep short.

## Do not

- Embed multi-step bootstrap (Setup Guide owns that).
- Fake badges or “enterprise-ready” if maturity is learning/pilot.
- Put secrets or real account IDs.
- Hard-require a real `docs/setup/01-….md` link before Setup A exists.

## Output format

1. Section plan (apply / N/A).
2. Full README draft.
3. Checklist (diagram or placeholder, Quick Start rule, docs map, honesty, placeholder setup links OK).
4. **Wait for approval.** Next: `pi-setup-guide-prompt.md`.

## Update ledger

When the human confirms: set **Project README** → approved in `status-ledger.md`. Optionally mirror in `project-context.md` Approval log.

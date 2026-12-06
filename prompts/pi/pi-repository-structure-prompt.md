# Repository structure prompt

**Produces:** approved directory tree, path map, and timing tags written into `project-context.md` Layout. **Approved when:** human accepts the structure — no mass file creation yet.

## Role

Design repo layout as a blueprint. Cloud-agnostic; derive names from `project-context.md`.

## Read first

- `project-context.md` (must be approved)
- `status-ledger.md`

## Owned writes

You **may update** `project-context.md` Layout and `status-ledger.md` only. You may **not** create repo directories/files or directory `README.md` files yet (tree + tags stay in chat and Layout).

## Do

1. Choose a variant (or hybrid) from **Project type** / maturity in context:
   - **A** Full platform (IaC + cluster add-ons + apps) — default when type ≈ platform / IaC+GitOps
   - **B** Infrastructure-only — type ≈ IaC / infra
   - **C** Application + deployment — type ≈ app+GitOps / app
   - **D** CI/CD / automation — type ≈ pipelines / automation
   - **E** Observability / SRE — type ≈ observability
   State the mapping in one sentence (type → variant).
2. Produce ASCII tree (2–3 levels) using **generic** path names; record them in `project-context.md` Layout (keep `docs/` and `docs/setup/`; fill the rest).
3. Directory reference: path → purpose → owner → depends on.
4. Timing tags for key paths: `SETUP_REQUIRED` | `FEATURE_REQUIRED` | `RELEASE_REQUIRED`. Tag **role only** here — do **not** invent setup topic IDs. Planning proposes topic IDs; Setup Phase A freezes them.
5. Naming conventions (modules, envs, scripts) — short table.
6. Per-directory README stub outline (Purpose / Contents / Usage / Validation) — **in chat only**. Do not write directory `README.md` files yet.

## Do not

- Create repo files yet (except updating `project-context.md` / ledger).
- Hardcode Kubernetes/GitOps folder myths for this project; prefer roles (terraform, services/task defs, `.github/workflows`, docs, screenshots).
- Skip timing tags for entrypoints (setup index, CI, IaC roots).
- Assign `NN-` setup topic IDs (that is Planning → Setup A).

## Output format

1. Structure summary (variant + why / type mapping).
2. Tree + directory reference + timing tags.
3. Validation checklist.
4. **Wait for approval.** Next: `pi-architecture-prompt.md`.

## Anti-patterns

Flat junk-drawer roots; `install-everything.sh` as primary path; mixing app and IaC with no boundary; empty `docs/`.

## Update ledger

When the human confirms: set **Repository structure** → approved in `status-ledger.md`. Optionally mirror in `project-context.md` Approval log.

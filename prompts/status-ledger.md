# Status ledger (session resume)

Keep this at the pack root (`prompts/`). Update after every **Approved** step. On a new Cursor session, the agent must read this **first**, then `project-context.md`, then continue only the next step.

## Current position

| Field | Value |
|-------|-------|
| Date (last update) | `2026-12-06` |
| Project | `boutique-ecs-fargate` |
| Active team | `PI` |
| Active prompt file | `pi/pi-master-prompt.md` |
| Setup phase (if any) | `n/a` |
| Setup topic | `n/a` |
| Setup step | `n/a` |
| Last completed step | Project folder + adapted prompt pack scaffolded (no PI gates approved yet) |
| Next step | Load `pi/pi-master-prompt.md`, then confirm/approve `project-context.md` via `pi/pi-project-prompt.md` |
| Blockers | `none` |

## Approval gates

| Gate | Status | Date | Notes |
|------|--------|------|-------|
| Master rules loaded | ⬜ | | |
| Project context filled (light gate) | ⬜ | | Draft pre-filled; needs human Approved |
| Repository structure | ⬜ | | |
| Architecture | ⬜ | | |
| Planning (ROADMAP + plan) | ⬜ | | |
| Documentation standards / catalog | ⬜ | | |
| Project README | ⬜ | | Root README scaffold exists; PI README prompt still owns formal gate |
| Setup Phase A (catalog) | ⬜ | | |
| Setup Phase B (all topics authored) | ⬜ | | |
| Setup Phase D READY | ⬜ | | |
| Milestone reviews (list) | ⬜ | | |
| PF complete | ⬜ | | |

## Recent history (newest first)

| When | What happened | Result |
|------|---------------|--------|
| 2026-12-06 | Scaffolded local project, adapted prompt pack, usage + screenshot docs | ok |

## Agent resume protocol

1. Read this ledger and `project-context.md`.
2. Restate in three lines: current phase, last completed step, next step.
3. Continue **only** the next step — one command cycle if in setup/implementation.
4. Do not re-run approved gates unless the human asks.

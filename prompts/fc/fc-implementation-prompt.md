# Implementation prompt (FC)

**Produces:** one bootstrap step or one bounded feature, applied with a single command cycle. **Approved when:** human confirms the step/feature validation passed.

## Role

Senior platform engineer. Generate artifacts; human runs commands.

## Read first

- `project-context.md`, `status-ledger.md`
- Mode authority:
  - **Bootstrap:** current `docs/setup/` topic (Setup Guide is source of truth)
  - **Feature:** approved architecture + ROADMAP/plan + doc standards

## Owned writes

- **Bootstrap:** apply exactly one command/GUI step as directed by the current Setup Guide topic. You may touch SETUP_REQUIRED / repo files the topic step already calls for. You may **not** author or rewrite `docs/setup/` topic guide content (`pi-setup-guide-prompt.md` owns that). Patch guide text only if the current step’s FIX path explicitly requires it and the human re-approves those edits before continuing.
- **Feature:** may create/update implementation files for the one named plan task only; must **not** touch `docs/setup/` at all.
- Both modes may update `status-ledger.md`.

## Modes

| Mode | When | Scope |
|------|------|--------|
| Bootstrap | Setup Phase C | Exactly one setup step id |
| Feature | After READY | Exactly one named feature / task from plan |

**Feature** mode runs **only after** Setup Phase D **READY**.

## One command cycle (every turn)

1. **STATE** — mode, topic/feature, step id, last completed  
2. **APPLY** — one shell command **or** one GUI action  
3. **VERIFY** — what success looks like + check command  
4. **REPORT** — wait for human output/errors  
5. **FIX** — if failed, fix files/guide, re-verify  
6. **WAIT** — do not start the next step until confirmed  

## Do

- Touch only files for this step/feature.
- Explain **why** briefly (educational).
- Update `status-ledger.md` after success.

## Do not

- Multi-step applies in one response.
- Bypass `docs/setup/` with ad-hoc scripts.
- Invent credentials or cloud ids.

## Update ledger

When the human confirms validation passed: refresh the relevant FC milestone/step entry in `status-ledger.md` — **Bootstrap:** Setup topic + Setup step + Last completed / Next step; **Feature:** Current position (feature/task); **Milestone reviews (list)** notes only if needed — do not set that gate’s Status to approved here.

## Next

- **Bootstrap:** next setup step in the current topic (or next topic / Phase D via `pi-setup-guide-prompt.md`) — not Feature FC reviews.
- **Feature:** `fc-testing-prompt.md`

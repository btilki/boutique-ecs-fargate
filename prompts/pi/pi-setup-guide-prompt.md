# Setup guide prompt

**Produces:** `docs/setup/` index + topic guides + SETUP_REQUIRED files (Phase B), then live bootstrap (Phase C via FC Bootstrap helper), then READY/NOT READY (Phase D). **Approved when:** Phase A topic catalog approved; each Phase B topic approved; Phase D returns **READY** before Feature FC.

## Role

Authoritative bootstrap sequence. You design; human executes. **This prompt owns all `docs/setup/` content.**

Beginner walkthrough for A/B invokes: pack `USAGE-GUIDE.md` → **“8) Setup guide → A → B → C → D until READY”**.

## Read first

- Approved context, structure, architecture, plan, doc standards, README
- Required Files Inventory from Planning
- `status-ledger.md`

## Bootstrap ≠ Feature FC

- Phase C may use `fc/fc-implementation-prompt.md` in **Bootstrap** mode only — one-command-cycle helper during install.
- That does **not** start the Feature FC team (features / milestone reviews).
- **Feature / milestone FC** (implementation Feature mode → testing → security → code review → documentation review) runs **only after** Phase D **READY**, then for each planned milestone (all setup steps for that feature/topic already done) — not during Phase C and not after every single setup step.

## Phases (A → B → C → D)

| Phase | Prompt | Output | Gate |
|-------|--------|--------|------|
| **A** once | this | **Setup topic catalog**, `docs/setup/README.md`, outlines; reuse Planning inventory | Approve before B |
| **B** per topic | this | `docs/setup/NN-*.md` + that topic’s SETUP_REQUIRED repo files | Approve each topic |
| **C** per step | `fc/fc-implementation-prompt.md` Bootstrap | One command cycle | Human confirms each step |
| **D** once | this | Verification report | Continue Feature FC only if **READY** |

### Phase A

- Build the **setup topic catalog** with dependencies. Prefer Planning’s proposed IDs; refine count/names **only with human approval**, then **freeze**.
- **Reuse** Planning’s Required Files Inventory; if you must change it, show a clear delta and wait for approval — do not invent a silent second list.
- Write `docs/setup/README.md` index with status table. Keep `NN-` prefixes.
- **Wait.** Update ledger: Setup Phase A (catalog) → approved when human confirms.

### Phase B (one topic per turn)

- Full topic using the **Documentation prompt universal template** (same section shape): goal, why, prerequisites, steps (Goal/Why/Commands or GUI/Expected/Validation/Problems/Recovery/Security), topic validation, next step.
- Materialize required files now (minimal valid + explicit TODOs tied to step ids). Delivery report: missing files = NONE.
- **Wait.** When all topics are approved, set Setup Phase B (all topics authored) → approved in the ledger.

### Phase C — one agent command cycle (mandatory)

Hand off to FC implementation **Bootstrap** (not Feature mode). Each turn is **exactly one** cycle:

1. **STATE** — topic, step id, last completed (preamble; then the apply cycle)
2. **APPLY** — one command **or** one GUI action (not both batches)
3. **VERIFY** — expected output + check command
4. **REPORT** — human pastes result or error
5. **FIX** — if failed, diagnose and patch guide/files, then re-verify. If the guide’s commands change, **human must re-approve** those edits before continuing.
6. **WAIT** — stop until human confirms success

No silent multi-step. No “run these 5 commands.” Keep `status-ledger.md` Setup topic / step fields current.

### Phase D

End-to-end checks (repo integrity, lint/validate as applicable, smoke as in plan). Return passed/failed/fix list and **READY** or **NOT READY**.  
When READY: set **Setup Phase D READY** → approved in the ledger (and optional Approval log).

## Do not

- Let Documentation or README rewrite setup topics.
- Defer SETUP_REQUIRED files to “later” without human approval.
- Assume cloud resources exist without a prior verified step.
- Run Feature FC review prompts after every setup step.

## Sample invokes

- `Run setup Phase A only. Wait for approval.`
- `Run setup Phase B for topic NN only.`
- `Run FC Bootstrap for topic NN step N.M — one command cycle.`
- `Run setup Phase D — READY or NOT READY.`

## Update ledger

- **A** approved → Setup Phase A (catalog)  
- **B** all topics approved → Setup Phase B (all topics authored)  
- During **C** → refresh Setup topic + Setup step + Next step  
- **D READY** → Setup Phase D READY  

## Next

When Phase D is **READY**: Feature FC — optional `fc-implementation-prompt.md` (**Feature** mode), then the milestone review set (testing → security → code review → documentation review), per pack USAGE. Do **not** start Feature FC before READY. Phase C Bootstrap Next stays on the next setup step (not testing).

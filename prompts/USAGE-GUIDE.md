# Usage guide — AWS ECS Fargate + Online Boutique

Walkthrough for running this pack against **boutique-ecs-fargate**. Prompt **definitions** live in [README.md](README.md); this file only says **which file to load** and **what you do**.

**This project**

| Choice | Value |
|--------|--------|
| Kind of result | Live reference with short window + teardown (screenshots before destroy) |
| Cloud / region | AWS / `eu-central-1` |
| Workload | Google Online Boutique (core services first; full 11 optional) |
| Orchestration | **ECS Fargate** + Service Connect (no Kubernetes) |
| Git + CI | GitHub + GitHub Actions (OIDC → AWS) |
| IaC | Terraform |
| Project folder | `Documents/projects/boutique-ecs-fargate` |
| Prompt pack | `prompts/` **inside this folder** (open the project in Cursor) |

**Rules for every step:** one prompt per chat (except master as standing rules). Read the agent output. Reply **Approved** before starting the next step. Keep `prompts/project-context.md` and `prompts/status-ledger.md` updated when a gate passes.

Also read: repo root [AGENTS.md](../AGENTS.md), [docs/prompt-kullanim-rehberi.md](../docs/prompt-kullanim-rehberi.md), [docs/ecs-proje-onerisi.md](../docs/ecs-proje-onerisi.md).

---

## 1) Open the project folder

1. In Cursor: **File → Open Folder** → `/Users/biroltilki/Documents/projects/boutique-ecs-fargate`.
2. Prompts are already under `prompts/` — do not re-copy from `Documents/prompts/…`.
3. Optional: keep the Cursor **ECS Project** chat for planning/coordination; code and files stay in this local folder.

→ **Approved** when this folder is the Cursor workspace root.

---

## 2) Load master once

1. Open a new chat in this workspace.
2. Drag in `prompts/pi/pi-master-prompt.md` (or paste into Cursor user/custom instructions for this work).
3. Say you are starting **boutique-ecs-fargate** (ECS Fargate + Service Connect + GHA OIDC) and that these rules stay for the session.
4. Confirm the agent restates the standing rules and points at the next prompt.

→ **Approved** when master rules are loaded. Do not attach master again in later chats unless you reset instructions.

---

## 3) Project → fill / confirm identity

1. New chat. Drag in `prompts/pi/pi-project-prompt.md`.
2. Point at the draft `prompts/project-context.md` (pre-filled from the proposal). Correct gaps; do not invent live account IDs or secrets.
3. Review name, path, stack (ECS Fargate, Terraform, GHA, ECR), scope (no K8s; CI deploys).

→ **Approved** when `project-context.md` is accepted. Next: structure.

---

## 4) Structure → accept Layout

1. New chat. Drag in `prompts/pi/pi-repository-structure-prompt.md`.
2. Ask for a layout suited to **Terraform modules + ECS services + GHA + Online Boutique** (see proposal §5–7). Accept only after the Layout table looks right.
3. Do not ask for mass file creation yet.

→ **Approved** when Layout / tree is accepted. Next: architecture.

---

## 5) Architecture → accept blueprint

1. New chat. Drag in `prompts/pi/pi-architecture-prompt.md`.
2. Ask for architecture under the Layout paths: ALB → Fargate → Service Connect, ECR, Secrets/SSM, CloudWatch, rolling + blue/green.
3. Review diagrams and sections; reject invented CIDRs or account numbers not in context. Expect ADR titles such as Fargate-not-EC2, CI-deploys-unlike-eks, Service Connect, blue/green native vs CodeDeploy.

→ **Approved** when architecture docs are accepted. Next: planning.

---

## 6) Planning → accept ROADMAP

1. New chat. Drag in `prompts/pi/pi-project-planning-prompt.md`.
2. Align phases with the proposal roadmap (skeleton → Boutique core → CI/CD → blue/green → observability → harden → proof/teardown).
3. Check phases, setup topic IDs, FR mapping, and screenshot/proof milestones; fix over-scoped “all 11 services day one” plans.

→ **Approved** when ROADMAP / plan / inventory are accepted. Next: documentation, then project README.

---

## 7) Documentation → project README

1. New chat. Drag in `prompts/pi/pi-documentation-prompt.md`. Approve the doc standard / template for this repo.
2. New chat. Drag in `prompts/pi/pi-readme-prompt.md`. Approve the **project** root README (links to Setup). That is not this pack’s README.

→ **Approved** when both documentation standards and the project README are accepted. Next: setup-guide.

---

## 8) Setup guide → A → B → C → D until READY

Use `prompts/pi/pi-setup-guide-prompt.md` for this whole chapter. Prefer a **new chat per phase or per topic** so history stays clear. Follow [docs/ekran-goruntusu-kontrol-listesi.md](../docs/ekran-goruntusu-kontrol-listesi.md) when a phase produces visible AWS/GitHub proof.

### 8A — Catalog once

1. Drag in `prompts/pi/pi-setup-guide-prompt.md`. Say: **Phase A only** — setup topic catalog + `docs/setup/README.md`.
2. Review topic list and order; ask for edits if needed.

→ **Approved** on the catalog before any topic body.

### 8B — One topic at a time

1. Same prompt file. Say: write **only** the next topic (e.g. `01-…`), guide + SETUP_REQUIRED files.
2. Review that topic; **Approved**; then request the next topic. Never “write all topics now.”

→ **Approved** when every catalog topic has an accepted guide.

### 8C — Bootstrap one command at a time

1. Drag in `prompts/fc/fc-implementation-prompt.md` in **Bootstrap** mode.
2. For each setup step: agent proposes **one** command or GUI action → you run it → paste result → fix if failed → you confirm before the next step.
3. Stay on topic order from the catalog. Do not start Feature-mode FC here.

→ Continue until all setup steps for all topics are done (or mark deferred applies clearly in the ledger).

### 8D — READY gate

1. Return to `prompts/pi/pi-setup-guide-prompt.md` for Phase D verification.
2. Accept **READY** only if the report matches your blueprint goals; otherwise **NOT READY** and fix listed gaps.

→ **Approved** when Phase D is **READY**. Feature FC may start only then.

---

## 9) FC at milestones

After READY (and when a plan milestone is complete):

1. **Feature work:** new chat → `prompts/fc/fc-implementation-prompt.md` in **Feature** mode → one feature / task → approve when validation passes.
2. **Milestone review set (once per milestone):** in separate chats, in order:
   - `prompts/fc/fc-testing-prompt.md` → approve plan / artifacts  
   - `prompts/fc/fc-security-prompt.md` → approve review  
   - `prompts/fc/fc-code-review-prompt.md` → approve review  
   - `prompts/fc/fc-documentation-review-prompt.md` → approve review  

Update `prompts/status-ledger.md` after each approval. Typical checkpoints: after VPC/ECS skeleton, after Boutique happy path, after CI deploy, after blue/green, after observability.

→ Move to PF only when planned milestones and reviews are done (or you explicitly stop at READY + docs).

---

## 10) PF — once at the end

Separate chats, in order:

1. `prompts/pf/pf-operations-runbook-prompt.md` → approve runbooks (include teardown).  
2. `prompts/pf/pf-release-prompt.md` → approve release / promote / rollback (task definition revision + blue/green).  
3. `prompts/pf/pf-repository-quality-prompt.md` → approve scorecard and fix list.

→ Pack complete when PF is approved, proof screenshots are collected, and (when ready) teardown is documented.

---

## Resume after closing Cursor

1. Open this **project** folder again.  
2. Read `prompts/status-ledger.md`, then `prompts/project-context.md`.  
3. Continue **only** the listed next step (one prompt / one command cycle).  
4. Do not re-run approved gates unless you ask to redo them.

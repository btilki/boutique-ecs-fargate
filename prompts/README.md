# Prompt pack — boutique-ecs-fargate

Markdown prompts for building this production-grade DevOps / platform blueprint with a human in the loop.

**This copy lives inside the project** under `prompts/` so Cursor can open one folder on Birol’s Mac and see both artifacts and prompt rules. See [ADAPTATIONS.md](ADAPTATIONS.md) for what changed vs the original pack at `~/Documents/prompts/DevOps Project Prompt Set`.

**Approve before next:** finish one step, review the output, say Approved, then run the next prompt. Do not batch silent multi-step applies.

| Root file | Role |
|-----------|------|
| [project-context.md](project-context.md) | Single source of truth for identity, stack, scope, and Layout paths. |
| [status-ledger.md](status-ledger.md) | Session resume: last/next step and approval gates. |
| [USAGE-GUIDE.md](USAGE-GUIDE.md) | Step-by-step how to run the pack for this ECS project. |
| [ADAPTATIONS.md](ADAPTATIONS.md) | Diff vs original pack (why prompts live here; ECS context). |

## Three teams

| Folder | Team | Job |
|--------|------|-----|
| [pi/](pi/) | **Project Initiation** | Once at the start: identity, layout, architecture, plan, docs, then setup until READY. |
| [fc/](fc/) | **Feature Cycle** | Bootstrap during Setup Phase C; after READY / at milestones: Feature implement, then testing, security, code, and docs review. |
| [pf/](pf/) | **Project Finish** | Once at the end: ops runbooks, release process, repository quality. |

## Prompts by name

### Root

- **project-context.md** — Project identity, languages, stack, maturity, scope, and Layout paths; every later prompt reads this and must not invent conflicting facts.
- **status-ledger.md** — Where you left off (last/next step, setup topic, gates); read first on a new Cursor session.

### PI (`pi/`)

- **pi-master-prompt.md** — Session rules: role, one step per turn, no fabricated versions or secrets; load first (usually as standing instructions).
- **pi-project-prompt.md** — Light gate that fills `project-context.md` only; no architecture, ROADMAP, or folder tree yet.
- **pi-repository-structure-prompt.md** — Folder tree and Layout paths with timing tags; designs blueprint only, no bulk file creation.
- **pi-architecture-prompt.md** — Architecture blueprint (layers, flows, failures, tradeoffs); no setup apply or infra dumps.
- **pi-project-planning-prompt.md** — ROADMAP, phases, Required Files Inventory, and FR ↔ setup topic mapping.
- **pi-documentation-prompt.md** — Documentation standard and universal template; does not write `docs/setup/` topic bodies.
- **pi-readme-prompt.md** — The **project repo’s** root README (links to Setup); not this pack’s README.
- **pi-setup-guide-prompt.md** — Owns `docs/setup/` through phases A→B→C→D until READY; Feature FC does not start before READY.

### FC (`fc/`)

- **fc-implementation-prompt.md** — Bootstrap (Setup Phase C) or Feature mode; exactly one command (or GUI action) cycle per turn.
- **fc-testing-prompt.md** — Risk-based test plan and commands for a feature or milestone.
- **fc-security-prompt.md** — Security review for the current milestone scope.
- **fc-code-review-prompt.md** — Code and design review for the milestone.
- **fc-documentation-review-prompt.md** — Documentation honesty and completeness review for the milestone.

### PF (`pf/`)

- **pf-operations-runbook-prompt.md** — Operations runbooks and day-2 operating procedures.
- **pf-release-prompt.md** — Versioning, promote path, release gates, and rollback.
- **pf-repository-quality-prompt.md** — Final quality scorecard and must-fix vs nice-to-have list.

## End-to-end order

```
Master → Project → Repository structure → Architecture → Planning
  → Documentation → Project README
  → Setup (A → B → C via FC Bootstrap → D READY)
  → FC Feature + milestone reviews (testing → security → code → docs)
  → PF (runbooks → release → quality)
```

For which file to open and what you do at each step, see [USAGE-GUIDE.md](USAGE-GUIDE.md).

## Project hard rules (from proposal)

- **No Kubernetes** in this repo (no EKS, Helm, Argo CD, Kyverno as runtime).
- **Compute:** ECS Fargate only (no EC2 launch type).
- **IaC:** Terraform; **CI:** GitHub Actions + OIDC; **region:** `eu-central-1`.
- **Deploy:** CI deploys deliberately (rolling + selected blue/green) — contrast with boutique-eks-gitops.
- **Discovery:** ECS Service Connect; **registry:** ECR with digest discipline.
- No secrets, account IDs, or access keys in prompts or docs.

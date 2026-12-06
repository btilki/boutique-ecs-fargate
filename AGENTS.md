# AGENTS.md — boutique-ecs-fargate

Standing instructions for any Cursor agent working in this folder on Birol Tilki’s Mac.

## Read first (every session)

1. `prompts/status-ledger.md` — resume position and approval gates  
2. `prompts/project-context.md` — identity, stack, scope (do not contradict)  
3. `prompts/USAGE-GUIDE.md` — which prompt next  
4. `docs/ecs-proje-onerisi.md` — design thesis  

Optional: `docs/prompt-kullanim-rehberi.md` (Turkish human guide), `docs/ekran-goruntusu-kontrol-listesi.md` (proof captures).

## Prompt pack convention

This repo vendors an adapted copy of Birol’s DevOps Project Prompt Set under `prompts/`.

| Team | Path | When |
|------|------|------|
| PI | `prompts/pi/` | Start → READY |
| FC | `prompts/fc/` | Setup Phase C Bootstrap; after READY for features + milestone reviews |
| PF | `prompts/pf/` | End: runbooks → release → quality |

**Order:** Master → Project → Structure → Architecture → Planning → Documentation → README → Setup A→B→C→D → FC milestones → PF.

**Human loop:** one prompt (or one command cycle) per turn; wait for **Approved** before the next gate. Do not batch silent multi-step applies.

Load `prompts/pi/pi-master-prompt.md` as standing rules at session start. Prefer dragging the next prompt file into a **new** chat per gate.

## Project hard rules

- **No Kubernetes** (no EKS, Helm, Argo CD, Kyverno as runtime).
- **ECS Fargate** only; Service Connect for discovery.
- **Terraform** for IaC; **GitHub Actions + OIDC** for CI/CD (CI deploys by design).
- Region target: **`eu-central-1`**.
- Never invent account IDs, digests, versions, or secrets; never commit secrets.
- Prefer maintainability; match `production-pilot` maturity with short live window + teardown.
- Screenshots go under `screenshots/` using names from `docs/ekran-goruntusu-kontrol-listesi.md`.

## Owned-writes discipline

Each prompt file states which paths it may write. Respect those boundaries. Setup Guide owns all of `docs/setup/`. Structure designs Layout only (no mass file create until Setup).

## Coordinator vs this folder

- Cursor **ECS Project** (coordinator) = planning / task tracking / docs in the Project store.  
- **This folder** = source of truth for code, Terraform, workflows, and local proof files.  
- Workers on this Mac must use this workspace path for file edits.

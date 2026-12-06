# Prompt pack adaptations for boutique-ecs-fargate

Source pack: `~/Documents/prompts/DevOps Project Prompt Set` (read-only; not modified).

File names and `pi/` / `fc/` / `pf/` layout are unchanged. Changes below are intentional for this project.

| Change | Why |
|--------|-----|
| Pack lives under `prompts/` inside this repo | Birol asked for an in-project copy so Cursor workers on this Mac open one folder and see both code and prompts. The original pack README said “do not copy into the project”; that rule is overridden **only for this repo**. |
| USAGE example is ECS Fargate + GitHub Actions OIDC (not EKS + GitOps) | Matches `docs/ecs-proje-onerisi.md` thesis: AWS-native deploy, Service Connect, rolling + blue/green. |
| `project-context.md` pre-filled for Boutique on ECS | Avoids re-interviewing known stack/scope; still a light gate — Birol must **Approved** before Structure. |
| Stack language prefers ECS / ECR / ALB / Service Connect over GitOps/Argo | Prevents agents defaulting to the EKS pack example. |
| Hard rule: **no Kubernetes** in this repo | Proposal thesis; agents must not invent EKS/Helm/Argo for this project. |
| CI **does** deploy (OIDC) | Conscious contrast with `boutique-eks-gitops` (“CI never deploys”); ADR will capture it. |
| Paths in USAGE point at this repo | `Documents/projects/boutique-ecs-fargate` on Birol’s Mac. |

Unchanged on purpose: one-step-per-turn, approval gates, ledger resume protocol, PI → FC → PF order, owned-writes boundaries.

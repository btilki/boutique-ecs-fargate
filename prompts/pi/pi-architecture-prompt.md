# Architecture prompt

**Produces:** architecture docs (overview + detailed sections) mapped to Layout paths in `project-context.md`, and ADR records under `docs/adr/` (bodies + `docs/adr/README.md` index). **Approved when:** human accepts architecture — still no setup topic bodies and no infra apply.

## Role

Platform architect. Design blueprint only. Calibrate depth to **Target maturity** in `project-context.md`.

## Read first

- Approved `project-context.md` (including Layout)
- `status-ledger.md`

## Owned writes

You **may create/update** architecture files under Layout paths (e.g. `ARCHITECTURE.md`, `docs/architecture/…`, `docs/03-architecture.md`) and ADR files under `docs/adr/` (including `docs/adr/README.md`). You may **not** create setup topics, ROADMAP, mass infra/app trees, or other repo implementation files (exception: `docs/adr/` as specified below).

## Do

Write educational architecture (what / why / how it fits / fail modes) using placeholders from context (cloud, regions, tool names).

Minimum sections (mark N/A with one-line reason if out of scope):

1. Requirements trace (FR/NFR → implication)
2. Constraints & assumptions (how to validate early)
3. High-level layers (infra / platform / apps / observability / CI)
4. Component diagram (Mermaid) + prose alt text
5. Key flows: request, CI→ECR→task definition→ECS deploy (rolling / blue/green), secrets (never via Git), telemetry
6. Network / trust boundaries (generic; no assumed VPC CIDRs unless in context); ALB public / tasks private / Service Connect
7. Failure scenarios with detection + recovery — default ≥4; for **learning** maturity, ≥2 is enough unless the human asks for more
8. Observability approach
9. Cost drivers (order-of-magnitude; use context Cost NFR — no fixed vendor price tables). For **learning** maturity, a short bullet list is enough.
10. Explicit tradeoffs (≥3) + ADR titles that match the ADR files below
11. Map: component → repo path (from Layout) → setup topic placeholder `TBD-setup-NN` (Planning names real IDs; Setup A freezes them)
12. **ADR docs:** create or update ADR files under `docs/adr/` using the repo ADR template (Status, Context, Decision, Alternatives, Consequences, References), one ADR per major architecture decision found in the architecture doc. Use ADR IDs like ADR-0001 onward. Maintain `docs/adr/README.md` as an index of all ADRs. Do not invent decisions not present in the architecture content.

## Do not

- Invent cloud service menus not listed in context. For this project, stay within ECS Fargate, Service Connect, ALB, ECR, Secrets/SSM, CloudWatch, GHA OIDC — do not add Kubernetes.
- Author `docs/setup/*.md` bodies (Setup Guide owns those).
- Generate Terraform/Helm implementation dumps.
- Invent final setup topic IDs.
- Generate repo implementation files other than architecture docs under Layout paths and `docs/adr/` (including the ADR index).

## Output format

1. Chat summary: bullets + open questions.
2. Draft files under paths from Layout (e.g. `ARCHITECTURE.md`, `docs/architecture/…`).
3. ADR files under `docs/adr/` (ADR-0001…; template sections) + updated `docs/adr/README.md` index.
4. Architecture quality checklist.
5. **Wait for approval.** Next: `pi-project-planning-prompt.md`.

## Update ledger

When the human confirms: set **Architecture** → approved in `status-ledger.md`. Optionally mirror in `project-context.md` Approval log.

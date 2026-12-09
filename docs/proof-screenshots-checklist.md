# Proof screenshots checklist

Target: **12** captures while the stack is live — **8** core (P01–P08) plus **4** more (O01–O04). Put **5–6** core shots in the README; keep the rest under `assets/images/`. Redact account IDs if needed. You can delete this working file after the proof set is done.

The agent **reminds you in chat** from **this file only** when a step unlocks a row (see `.cursor/rules/proof-screenshots.mdc`). Remind every open row the same way. Mark **Done** when captured. Prefer storing captures under `assets/images/` or `assets/images/setup/` like AKS/EKS.

Suggested path: `assets/images/proof-NN-short-name.png`

## Capture rules

- Show region `eu-central-1` and the resource name when possible.
- Keep enough UI chrome to identify the product (ECS, ALB, ECR, Actions, browser URL).
- Do not commit secrets or tokens.

## Core set (required)

| ID | Capture | When (trigger) | Suggested file | Done |
|----|---------|----------------|----------------|------|
| P01 | Architecture diagram (ALB → Fargate → Service Connect → ECR / Secrets / CloudWatch) | Architecture approved / diagram exported | `architecture-overview.png` | ✅ |
| P02 | Browser: `https://…` storefront returns 200 | First public HTTPS 200 | `proof-02-https-storefront.png` | ✅ |
| P03 | ECS services running + Service Connect / Cloud Map binding | Core services + SC wired | `proof-03-ecs-service-connect.png` | ✅ |
| P04 | Browser: add-to-cart or checkout happy path | Happy path works | `proof-04-checkout.png` | ✅ |
| P05 | Green GitHub Actions deploy (OIDC) **and** new task definition revision | First green OIDC deploy | `proof-05-deploy-revision.png` | ✅ |
| P06 | ECR image with digest / immutable tag | Image pushed to ECR | `proof-06-ecr-digest.png` | ✅ |
| P07 | ECS native blue/green (or traffic shift) for frontend | Blue/green run | `proof-07-blue-green.png` | ✅ |
| P08 | Destroy success **or** empty cluster after teardown | Teardown done | `proof-08-torn-down.png` | ⬜ |

## README pick (5–6 of the core set)

Prefer: **P01, P02, P03, P05, P07**, plus **P04** or **P08**.

## Additional set (O01–O04 — same reminder duty)

| ID | Capture | When (trigger) | Suggested file | Done |
|----|---------|----------------|----------------|------|
| O01 | CloudWatch alarm test (ALARM → OK) | Observability / alarm test | `proof-o01-alarm-test.png` | ✅ |
| O02 | Trivy / Checkov green (or intentional fail) in Actions | CI security gate | `proof-o02-scan-gate.png` | ✅ |
| O03 | Distinct task execution role vs task role | IAM / task def review | `proof-o03-task-roles.png` | ✅ |
| O04 | ACM certificate Issued | TLS / ACM setup | `proof-o04-acm-issued.png` | ✅ |

## Status note

Reference proof set complete when **all 12** rows (P01–P08 and O01–O04) are Done. Do not soft-skip O0x in chat reminders.

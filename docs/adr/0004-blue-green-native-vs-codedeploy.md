# ADR-0004: Native blue/green; CodeDeploy as alternative

- Status: Accepted
- Date: 2026-12-06

## Context

Progressive delivery on the EKS sibling uses Argo Rollouts. On ECS, teams historically used CodeDeploy blue/green with load balancer target groups. AWS also documents **ECS native blue/green** paths (including with Service Connect / traffic shifting). This reference should pick one primary path and document the other.

## Decision

- **Primary:** ECS **native blue/green** for **frontend** (and optionally one backend later).
- Default for other services: **rolling** update via new task definition revision.
- **CodeDeploy blue/green** is documented as an **alternative** only — not the default implementation.

## Alternatives

| Option | Role |
|--------|------|
| CodeDeploy blue/green as default | Valid in orgs standardized on CodeDeploy; not the default here |
| Rolling only everywhere | Simpler, but misses progressive-delivery proof (FR-05) |

## Consequences

- Positive: One clear proof path for progressive delivery; fewer moving parts than Rollouts + mesh.
- Negative: Native blue/green behavior and console/API details must be learned and runbooked; CodeDeploy-centric readers need the alternative section.
- Follow-ups: Rollback runbook; proof screenshot **P07**; alarm-based fail conditions where supported.

## References

- [architecture.md](../architecture.md)
- AWS ECS blue/green deployment documentation
- AWS CodeDeploy blue/green for ECS (alternative)

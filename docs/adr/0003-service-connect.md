# ADR-0003: ECS Service Connect for discovery

- Status: Accepted
- Date: 2026-12-06

## Context

Online Boutique services call each other (often over gRPC). On Kubernetes that is Service DNS and optional mesh. On ECS we need discovery and sane east-west connectivity without standing up a service mesh or Kubernetes.

## Decision

- Use **ECS Service Connect** with a **Cloud Map** namespace for service discovery.
- Wire core services (frontend, productcatalog, cart, checkout, redis-cart) through Service Connect.
- Prefer Service Connect-friendly settings for gRPC where Boutique requires it.
- Use Service Connect capabilities that support blue/green test traffic where the native blue/green path needs them.

## Alternatives

| Option | Why not now |
|--------|-------------|
| Cloud Map only + manual client config | More custom glue; weaker fit for modern ECS |
| Service mesh (App Mesh / third party) | Extra control plane; out of scope for this reference |
| Hard-coded task IPs / ALB for every hop | Fragile and noisy for many backends |

## Consequences

- Positive: Boutique-style discovery without Kubernetes; aligns with ECS platform docs.
- Negative: Operators must learn Service Connect semantics; debugging differs from K8s DNS.
- Follow-ups: Document client service names in `services/` and setup topics.

## References

- [architecture.md](../architecture.md)
- AWS ECS Service Connect documentation

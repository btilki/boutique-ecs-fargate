# ADR-0002: CI deploys via OIDC (unlike EKS GitOps)

- Status: Accepted
- Date: 2026-12-06

## Context

[boutique-eks-gitops](https://github.com/btilki/boutique-eks-gitops) uses digest-only GitOps: CI must **not** deploy; Argo CD applies Git. ECS’s usual path is different: push an image, register a task definition revision, update the service. Mixing “CI never deploys” into ECS would fight the platform and blur the series comparison.

## Decision

- **GitHub Actions deploys** to ECS using **OIDC** (repo + branch trust; no long-lived access keys).
- Deploy flow: register task definition revision → update service (rolling) or native blue/green for selected services.
- Document this as an intentional contrast with boutique-eks-gitops, not an accident.

## Alternatives

| Option | Why not now |
|--------|-------------|
| CI never deploys + GitOps reconcile for ECS | Possible with extra tooling; not the AWS-native ECS story this repo teaches |
| Static IAM user keys in CI | Rejected — fails the security NFR |

## Consequences

- Positive: Clear ECS delivery story; easy to show revision bumps and pipeline proof.
- Negative: Pipeline IAM must stay least-privilege; a bad workflow can change production-like `ref` directly.
- Follow-ups: Separate deploy vs destroy roles; manual approval on destroy; pin OIDC to repo/branch.

## References

- [architecture.md](../architecture.md)
- boutique-eks-gitops ADR on digest-only GitOps (CI never deploys)

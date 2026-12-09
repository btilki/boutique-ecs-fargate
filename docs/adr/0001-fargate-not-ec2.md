# ADR-0001: Fargate, not EC2 launch type

- Status: Accepted
- Date: 2026-12-06

## Context

This reference runs Online Boutique on ECS. ECS supports Fargate and EC2 launch types. The series already shows Kubernetes node operations elsewhere. Here the goal is an AWS-native container platform with low host management and a clean teardown path.

## Decision

- Use **ECS Fargate only**.
- Do **not** use the EC2 launch type for this reference.
- Size tasks small (about 0.25–0.5 vCPU) and keep `desiredCount=1` unless a proof step needs otherwise.

## Alternatives

| Option | Why not now |
|--------|-------------|
| EC2 launch type | More patching, capacity, and teardown surface; weaker fit for this reference’s thesis |
| Mix Fargate + EC2 | Extra complexity without a clear gain for Boutique |

## Consequences

- Positive: No node groups to patch; teardown is mostly ECS/ALB/VPC destroy; matches many ECS platform designs.
- Negative: Less control over instance family and packing density; Fargate price model differs from EC2.
- Follow-ups: Optional Fargate Spot for stateless services; document in cost notes.

## References

- [architecture.md](../architecture.md)
- AWS ECS launch types documentation

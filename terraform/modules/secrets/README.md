# Module: secrets

Purpose: Secrets Manager values for Boutique (starts with redis-cart password) plus split ECS **execution** vs **task** roles.

- Secret values are generated in AWS — never committed.
- Task role stays minimal until services need AWS APIs.
- Proof optional **O03**: show distinct execution vs task roles in IAM/ECS.

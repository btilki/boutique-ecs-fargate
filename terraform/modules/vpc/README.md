# Module: vpc

Purpose: 2-AZ VPC with public/private subnets and a **single** NAT Gateway.

| Input | Notes |
|-------|--------|
| `name` | Prefix |
| `cidr` | Default `10.40.0.0/16` |
| `azs` | Exactly two AZs |

Used by: setup topic 04. Teardown: topic 14.

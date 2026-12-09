# Runbook — Teardown (ordered destroy)

Audience: Operator
Setup: Topic 14 · Milestone M6 — clean teardown
Full steps: [`../guides/setup/14-teardown.md`](../guides/setup/14-teardown.md)

**When to use:** Live `ref` stack must stop costing (after proof or early abort). Numbered narrative lives in topic 14; this page is the short ordered checklist.

## Purpose

Remove paid reference resources: ECS services, ALB, NAT, VPC, ECR repos owned by state, alarms, then optionally the remote state backend. **Never delete the state backend while foundation resources still exist.**

## Order (do not reorder)

```text
0. Stop CI / cancel in-flight deploy or build
1. Inventory VPC / ALB / NAT / ECS (save IDs)
2. terraform destroy (terraform/envs/ref) — local or destroy.yml
3. Orphan audit (ALB, NAT, ECS, ECR, EIP)
4. Decide remote state bucket (last; S3-native lockfile — no DynamoDB lock table)
5. Capture P08; mark README reference (torn down)
```

## Hard rules

| Do | Do not |
|----|--------|
| Destroy foundation before the state backend | Empty or delete the state bucket first |
| Use `eu-central-1` consistently | Assume gone without CLI/Console check |
| Record intentional keepers (shared ACM, etc.) | Ad-hoc deletes outside this order |
| Confirm GHA input `destroy-ref` | Leave ALB/NAT running “for later” |

## 0 — Stop CI churn

```bash
# GitHub Actions: cancel running deploy / build-scan-push for this repo
# Do not dispatch deploy until destroy finishes
```

## 1 — Inventory

```bash
export AWS_REGION=eu-central-1
cd "$(git rev-parse --show-toplevel)"
VPC_ID=$(terraform -chdir=terraform/envs/ref output -raw vpc_id 2>/dev/null || true)
CLUSTER=$(terraform -chdir=terraform/envs/ref output -raw ecs_cluster_name 2>/dev/null || true)
echo "VPC=${VPC_ID} CLUSTER=${CLUSTER}"
```

## 2 — Terraform destroy

**Local:**

```bash
cd "$(git rev-parse --show-toplevel)/terraform/envs/ref"
test -f ../../backend.hcl && test -f terraform.tfvars
terraform init -backend-config=../../backend.hcl -reconfigure
terraform plan -destroy -out=destroy.tfplan
terraform apply destroy.tfplan
```

**GitHub Actions:** workflow `destroy` → `confirm` = `destroy-ref` → var `AWS_ROLE_GHA_DESTROY_ARN` + secrets `TF_STATE_BUCKET`, `TF_STATE_LOCK_TABLE`, `TF_TFVARS`.

Duration: often 10–20+ minutes (NAT / ENIs).

## 3 — Orphan audit

```bash
export AWS_REGION=eu-central-1
aws elbv2 describe-load-balancers --region "$AWS_REGION" \
  --query "LoadBalancers[?contains(LoadBalancerName,'boutique-ecs')].[LoadBalancerName,State.Code]" --output table
aws ec2 describe-nat-gateways --region "$AWS_REGION" \
  --query 'NatGateways[?State==`available`].[NatGatewayId,VpcId]' --output table
aws ecs list-clusters --region "$AWS_REGION" --output text
aws ecr describe-repositories --region "$AWS_REGION" \
  --query "repositories[?contains(repositoryName,'boutique-ecs')].repositoryName" --output text || true
```

Delete true orphans manually; note anything you keep on purpose.

## 4 — Remote state (last)

```bash
# Only after step 2 succeeded and audit is clean enough.
# Values from private backend.hcl — never commit.

# Option A — keep empty backend for rebuild (document)
# Option B — destroy backend:
# aws s3 rm "s3://${TF_STATE_BUCKET}" --recursive
# aws s3api delete-bucket --bucket "${TF_STATE_BUCKET}" --region eu-central-1
# Optional: delete leftover DynamoDB lock table if you still have one from an older design
# aws dynamodb delete-table --table-name boutique-ecs-fargate-tf-locks --region eu-central-1
```

## 5 — Evidence

- **P08** → `assets/images/proof-08-torn-down.png`
- README maturity → **reference (torn down)**
- Topic 14 sign-off PASS

## Related

- [rollback-blue-green](rollback-blue-green.md) — not used during teardown
- [operations](../operations.md)
- [security](../security.md) — destroy role breadth

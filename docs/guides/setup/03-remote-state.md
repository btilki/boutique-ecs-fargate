# 03 — Terraform remote state

## Purpose

Create durable, locked Terraform remote state in `eu-central-1` (S3 bucket + S3-native `use_lockfile`) and wire `terraform/envs/ref` to use it. Do **not** create VPC/ECS in this topic.

## When to use

After [02 — Repo foundation](02-repo-foundation.md). Before [04 — Network, ECS, ECR, IAM](04-network-ecs-ecr-iam.md).

## Prerequisites

| Need | Notes |
|------|--------|
| Topics 01–02 | Checklists PASS; `make docs-check` OK |
| AWS auth | `aws sts get-caller-identity` works |
| IAM | Permission to create S3 buckets and DynamoDB tables |
| Topic 03 files | Present in the repo (this delivery) |

## Context

Local `terraform.tfstate` is unsafe for a shared reference. S3 versioning plus **S3-native state locking** (`use_lockfile = true`, Terraform ≥ 1.10) is the backend for this project. Do **not** use deprecated `dynamodb_table`. Cost is low; destroy the state bucket in topic 14.

## Steps

### Step 1 — Choose state bucket name

| | |
|--|--|
| **Goal** | Globally unique bucket name recorded for `backend.hcl` |
| **Why** | S3 names are global; collisions break `init` |
| **Commands** | See below |
| **Expected** | Printed `TF_STATE_BUCKET` |
| **Validation** | `names: OK` |

```bash
export AWS_REGION=eu-central-1
export AWS_DEFAULT_REGION=eu-central-1

ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "Account: ${ACCOUNT_ID}"

export TF_STATE_BUCKET="boutique-ecs-fargate-tfstate-${ACCOUNT_ID}"

echo "TF_STATE_BUCKET=${TF_STATE_BUCKET}"
test -n "${TF_STATE_BUCKET}" && echo "names: OK"
```

Store the value in a private note. **Do not commit** account-specific `backend.hcl`.

### Step 2 — Create S3 state bucket

| | |
|--|--|
| **Goal** | Bucket with versioning, encryption, public access block |
| **Why** | Recoverable, encrypted state store |
| **Commands** | See below |
| **Expected** | Bucket exists in `eu-central-1` |
| **Validation** | `bucket: OK` |

```bash
# Re-export TF_STATE_BUCKET if new shell

aws s3api create-bucket \
  --bucket "${TF_STATE_BUCKET}" \
  --region eu-central-1 \
  --create-bucket-configuration LocationConstraint=eu-central-1

aws s3api put-bucket-versioning \
  --bucket "${TF_STATE_BUCKET}" \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption \
  --bucket "${TF_STATE_BUCKET}" \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

aws s3api put-public-access-block \
  --bucket "${TF_STATE_BUCKET}" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

aws s3api head-bucket --bucket "${TF_STATE_BUCKET}" && echo "bucket: OK"
```

If the bucket already exists and is yours, skip create and still verify versioning/encryption/public access block.

#### Manual — verify in Console (optional)

1. Console → region **Europe (Frankfurt)**.
2. **S3** → Buckets → open `${TF_STATE_BUCKET}`.
3. **Properties** → confirm **Bucket Versioning** = Enabled; **Default encryption** present.
4. **Permissions** → **Block public access** = all four On.
5. Do not upload objects by hand; Terraform will write state after topic 04+.

### Step 3 — (Optional) Remove old DynamoDB lock table

| | |
|--|--|
| **Goal** | Delete a leftover DynamoDB lock table if you created one under the old design |
| **Why** | Locking is now S3 `use_lockfile` only — the table is unused cost/noise |
| **Commands** | See below |
| **Expected** | Table gone **or** already absent |
| **Validation** | `lock-cleanup: OK` |

Skip this step on a fresh rebuild that never created `boutique-ecs-fargate-tf-locks`.

```bash
# Only if the deprecated DynamoDB lock table exists in your account:
aws dynamodb delete-table --region eu-central-1 --table-name boutique-ecs-fargate-tf-locks 2>/dev/null || true
echo "lock-cleanup: OK"
```

### Step 4 — Write local `backend.hcl`

| | |
|--|--|
| **Goal** | Gitignored backend config filled from example |
| **Why** | Partial backend config for `terraform init` |
| **Commands** | See below |
| **Expected** | `terraform/backend.hcl` exists and is ignored |
| **Validation** | `backend.hcl: OK` |

```bash
cp terraform/backend.hcl.example terraform/backend.hcl

sed -i.bak -e "s/<TF_STATE_BUCKET>/${TF_STATE_BUCKET}/" terraform/backend.hcl
rm -f terraform/backend.hcl.bak

test -f terraform/backend.hcl
grep -q 'use_lockfile' terraform/backend.hcl && echo "lockfile: OK"
git check-ignore -q terraform/backend.hcl && echo "backend.hcl: OK (ignored)" || echo "WARN: ensure backend.hcl is gitignored"
```

#### Manual — check the file by eye

Open `terraform/backend.hcl` and confirm each line:

| Line | Must be |
|------|---------|
| `bucket` | Your unique bucket name (no `<PLACEHOLDER>`) |
| `key` | `envs/ref/terraform.tfstate` |
| `region` | `eu-central-1` |
| `encrypt` | `true` |
| `use_lockfile` | `true` |
| `dynamodb_table` | **Absent** (deprecated) |

### Step 5 — Init env `ref` against remote state

| | |
|--|--|
| **Goal** | `terraform init` succeeds with empty root (backend + versions only) |
| **Why** | Prove locking backend before modules land in topic 04 |
| **Commands** | See below |
| **Expected** | Init OK; no resource apply |
| **Validation** | `init: OK` |

```bash
cd terraform/envs/ref
terraform init -input=false -backend-config=../../backend.hcl
cd ../../..
echo "init: OK"
```

Do **not** run `terraform apply` yet.

### Step 6 — Topic 03 gate checklist

| | |
|--|--|
| **Goal** | Explicit PASS before topic 04 |
| **Why** | Clear handoff |
| **Commands** | Checklist |
| **Expected** | All PASS |
| **Validation** | Continue only if all PASS |

```bash
test -f terraform/backend.hcl.example && echo "example: PASS" || echo "example: FAIL"
test -f terraform/envs/ref/backend.tf && test -f terraform/envs/ref/versions.tf && echo "ref stubs: PASS" || echo "ref stubs: FAIL"
test -f terraform/backend.hcl && git check-ignore -q terraform/backend.hcl && echo "local backend: PASS" || echo "local backend: FAIL"
grep -q 'use_lockfile' terraform/backend.hcl && echo "lockfile: PASS" || echo "lockfile: FAIL"
aws s3api head-bucket --bucket "${TF_STATE_BUCKET}" >/dev/null && echo "s3: PASS" || echo "s3: FAIL"
```

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `BucketAlreadyOwnedByYou` | Re-run | Treat as success; verify settings |
| `BucketAlreadyExists` | Name taken globally | Change `TF_STATE_BUCKET` suffix |
| `IllegalLocationConstraintException` | Wrong create-bucket args | Use `LocationConstraint=eu-central-1` |
| `init` access denied | IAM / wrong account | Fix credentials; confirm bucket/table names |
| `backend.hcl` shows in `git status` | Not ignored | Confirm `.gitignore` has `backend.hcl` |

## Fail modes

| If skipped | Later impact |
|------------|--------------|
| Local-only state | Lost laptop / no lock → conflicting applies |
| Unencrypted / public bucket | State exposure risk |
| `use_lockfile` false / missing | No state lock on concurrent applies |

## Security

- Never commit `terraform/backend.hcl` or raw state files.
- Restrict who can read the state bucket (state may hold sensitive attributes later).
- Prefer SSO / short-lived creds for operators.

## Next step

When the topic 03 checklist is **PASS**, go to [04 — Network, ECS, ECR, IAM](04-network-ecs-ecr-iam.md).

---

### Delivery report (Phase B — topic 03)

| Path | Status |
|------|--------|
| `docs/guides/setup/03-remote-state.md` | created |
| `terraform/backend.hcl.example` | created |
| `terraform/envs/ref/backend.tf` | created |
| `terraform/envs/ref/versions.tf` | created |

**Missing files for topic 03: NONE**
**Note:** S3 bucket and local `backend.hcl` are created when **you** run Phase C — not by this authoring step.

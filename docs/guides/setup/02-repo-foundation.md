# 02 — Repo foundation

## Purpose

Create the series-aligned repository spine (directories, root meta files, local lint hooks) so later topics share stable paths. This topic does **not** create AWS resources.

## When to use

After [01 — Prerequisites](01-prerequisites.md). Before [03 — Remote state](03-remote-state.md).

## Prerequisites

| Need | Notes |
|------|--------|
| Topic 01 checklist | All lines PASS |
| Repo root | Working tree contains `docs/guides/setup/` |
| Git | Local `.git` recommended; remote can be wired here if still missing |

## Context

Terraform modules, `services/`, and GitHub Actions need an agreed tree before the first apply. Layout rules: [project Layout](../../../project-context.md) · [boutique-series-layout](../../../.cursor/rules/boutique-series-layout.mdc). ADRs already exist from the architecture gate.

## Steps

### Step 1 — Verify directory tree

| | |
|--|--|
| **Goal** | Confirm Layout directories exist |
| **Why** | Later topics write into these paths |
| **Commands** | See below |
| **Expected** | Every path prints `OK` |
| **Validation** | `tree: OK` |

```bash
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

for d in \
  terraform/modules terraform/envs/ref \
  services/frontend services/productcatalog services/cart services/checkout services/redis-cart \
  docs/adr docs/runbooks docs/guides/setup \
  .github/workflows assets/images assets/images/setup \
  scripts tests examples
 do
  test -d "$d" && echo "OK  $d" || echo "MISSING  $d"
done

test -d terraform && test -d services && test -d docs/adr && echo "tree: OK"
```

If any path is `MISSING`, create only that path (do not invent alternate layouts):

```bash
mkdir -p <MISSING_PATH>
touch <MISSING_PATH>/.gitkeep
```

### Step 2 — Verify root meta files

| | |
|--|--|
| **Goal** | LICENSE, Makefile, ignore, lint configs present |
| **Why** | Series root habits; local validation without cloud apply |
| **Commands** | See below |
| **Expected** | Each file exists |
| **Validation** | `meta: OK` |

```bash
for f in \
  LICENSE Makefile .gitignore \
  .pre-commit-config.yaml .gitleaks.toml .yamllint.yml \
  terraform/README.md services/README.md
 do
  test -f "$f" && echo "OK  $f" || echo "MISSING  $f"
done

test -f LICENSE && test -f Makefile && echo "meta: OK"
```

These files are authored with this topic. Prefer verifying over hand-rewriting.

### Step 3 — Run local Makefile checks

| | |
|--|--|
| **Goal** | `make help`, `make lint`, `make docs-check` succeed |
| **Why** | Catch missing spines before Terraform work |
| **Commands** | See below |
| **Expected** | Targets print OK |
| **Validation** | Exit code 0 |

```bash
make help
make lint
make docs-check
```

### Step 4 — Optional pre-commit install

| | |
|--|--|
| **Goal** | Hooks available locally |
| **Why** | Catch secrets/fmt before push |
| **Commands** | See below |
| **Expected** | `pre-commit` runs or you defer with a note |
| **Validation** | Hook install succeeds **or** explicitly skipped |

```bash
command -v pre-commit >/dev/null && pre-commit install && pre-commit run --all-files || echo "SKIP: install pre-commit later"
```

Terraform validate hooks may no-op until `terraform/envs/ref` has a root module (topic 04).

### Step 5 — GitHub remote (if still missing)

| | |
|--|--|
| **Goal** | `origin` points at your GitHub repo |
| **Why** | Required for Actions OIDC later |
| **Commands** | See below |
| **Expected** | `git remote -v` shows github.com |
| **Validation** | Remote fetch URL set |

**Path A — remote exists**

```bash
git remote -v
```

**Path B — create and link (manual GitHub GUI)**

1. Open [github.com/new](https://github.com/new).
2. **Owner:** your user or org (`<GITHUB_OWNER>`).
3. **Repository name:** `boutique-ecs-fargate` (or your chosen name — keep it consistent with tfvars `github_repo`).
4. Visibility: Public or Private (your choice).
5. **Do not** check “Add a README”, `.gitignore`, or license if this local tree already has files (avoids a divergent first commit).
6. Create repository.
7. On the empty-repo page, copy the SSH or HTTPS URL, then locally:

```bash
git remote add origin git@github.com:<GITHUB_OWNER>/boutique-ecs-fargate.git
# or HTTPS: https://github.com/<GITHUB_OWNER>/boutique-ecs-fargate.git
git remote -v
# When ready (after you commit):
# git push -u origin main
```

Replace `<GITHUB_OWNER>`. Do not invent an owner you do not control. Topic 08 needs the remote (and a push of workflow YAML) before Actions matter.

**After first push — quick Actions check**

1. GitHub → your repo → **Settings** → **Actions** → **General**.
2. **Actions permissions:** allow Actions (org policy permitting) — e.g. “Allow all actions and reusable workflows” or your org’s equivalent.
3. **Workflow permissions:** default is fine; workflows already request `id-token: write` for OIDC.
4. Save. Later (topics 08 / 09 / 14) you will use **Settings → Secrets and variables → Actions**:
   - **Variables** tab → role ARNs (`AWS_ROLE_GHA_*`)
   - **Secrets** tab → destroy backend values (`TF_STATE_*`, `TF_TFVARS`)

### Step 6 — Topic 02 gate checklist

| | |
|--|--|
| **Goal** | Explicit PASS before topic 03 |
| **Why** | Clear handoff |
| **Commands** | Checklist |
| **Expected** | All PASS |
| **Validation** | Continue only if all PASS |

```bash
test -d terraform/envs/ref && echo "dirs: PASS" || echo "dirs: FAIL"
test -f LICENSE && test -f Makefile && echo "meta: PASS" || echo "meta: FAIL"
make docs-check >/dev/null && echo "make docs-check: PASS" || echo "make docs-check: FAIL"
```

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `MISSING` dirs | Incomplete materialize | `mkdir -p` + `.gitkeep` for listed paths only |
| `make docs-check` fails | Missing guide/ADR | Restore from Git / re-copy topic 02 delivery |
| `pre-commit` not found | Not installed | `pip`/`brew` install or SKIP until later |
| `git rev-parse` fails | Not a git repo | `git init` then add remote (Step 5) |

## Fail modes

| If skipped | Later impact |
|------------|--------------|
| No stable tree | Module and workflow paths drift |
| No `.gitignore` | Risk of committing state/secrets |
| No LICENSE/Makefile | Series parity and local gates missing |

## Security

- Keep `backend.hcl` and `*.tfvars` ignored (see `.gitignore`).
- Never commit AWS keys or GitHub tokens.
- gitleaks hook is configured; do not disable it to “make CI green.”

## Next step

When the topic 02 checklist is **PASS**, go to [03 — Remote state](03-remote-state.md).

---

### Delivery report (Phase B — topic 02)

| Path | Status |
|------|--------|
| `docs/guides/setup/02-repo-foundation.md` | created |
| `LICENSE` | created (Apache 2.0) |
| `Makefile` | created |
| `.gitignore` | created |
| `.pre-commit-config.yaml` | created |
| `.gitleaks.toml` | created |
| `.yamllint.yml` | created |
| `terraform/README.md`, `services/README.md`, `tests/README.md`, `scripts/README.md`, `examples/README.md` | created |
| Layout dirs + `.gitkeep` under modules / envs/ref / services / workflows / … | created |

**Missing files for topic 02: NONE**

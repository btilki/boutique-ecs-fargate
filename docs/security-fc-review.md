# Security review (FC) — project baseline

**Mode:** Project baseline (after Setup Phase D READY; `ref` torn down).
**Maturity:** short-lived reference — not bank-grade / multi-account.
**Scope:** repo controls + documented live posture; no new AWS mutation.
**Feature-delta note:** `make tf-validate` / `scripts/tf-validate.sh` add no secrets surface (local fmt/validate only).

Assumptions: OIDC trust matches `main`; Trivyignore entries were reviewed for Boutique `v0.10.5`; destroy confirm string remains required for GHA.

## Findings

| Sev | Evidence | Impact | Fix (guidance only) | Verify |
|-----|----------|--------|---------------------|--------|
| Med | `terraform/modules/iam_github_oidc/` destroy policy + `.checkov.yaml` skips `CKV_AWS_107`…`356` | Broad destroy IAM can delete many account resources if the role is assumed outside teardown intent | Keep manual `destroy-ref` confirm; optionally split destroy further or add Conditions; treat as stretch for this maturity | Review trust + policy ARNs; dry-run destroy role assume in a break-glass drill |
| Med | `.github/trivy/upstream-mirror.trivyignore` + `docs/security.md` | Accepted upstream CVEs can ship if ignore grows unchecked | On image bumps, re-run Trivy without ignore and refresh the list; prefer newer Boutique tags | `build-scan-push` green; ignore file diff in PR review |
| Med | `docs/security.md` — redis may run passwordless on private Service Connect | Lateral movement inside the VPC/SC mesh if a task is compromised | Enable Secrets Manager `requirepass` before any broader exposure; keep redis off public SGs | Task def secret refs; redis AUTH test from a debug task |
| Low | Cosign not required (`docs/security.md` out of scope) | Weaker supply-chain attest vs AKS/EKS siblings | Optional stretch: cosign sign/verify in `build-scan-push` | Signature present in ECR / CI step |
| Low | Alarms with empty SNS actions (`terraform/modules/observability/`) | No page on ALARM for a rebuilt live window | Accept for short-lived ref; add SNS/Chatbot only if you keep `ref` up longer | Alarm actions non-empty when enabled |
| Low | Many intentional Checkov skips (`.checkov.yaml`) — public ALB 80/443, no WAF, no ALB access logs, no CMK | Demo exposure and weaker forensics if `ref` is left up | Do not remove demo skips silently; revisit if maturity rises | `make checkov` stays 0 fail; skip reasons remain commented |
| Info | `.gitignore` covers `terraform.tfvars`, `backend.hcl`, `.env` | Secrets hygiene baseline is sound | Keep local `tfplan-*` uncommitted (or ignore `tfplan-*`) | `git status` clean of secrets/state |
| Info | Checkov local run (FC testing) | Policy gate evidence | None | `Passed checks: 157, Failed: 0` |
| Info | P08 redacted account ID in `assets/images/proof-08-torn-down.png` | Proof hygiene | Continue redacting account IDs in new shots | Visual review of proof PNGs |

## Not claimed (already honest in `docs/security.md`)

- No Kyverno / cluster admission
- No org SCPs / multi-account
- No 24×7 paging
- No full 11-service penetration test

## Disposition

No **Critical** findings in-repo for this maturity. Medium items are **known tradeoffs** already documented; fixes are optional follow-ups, not blockers for PF on a torn-down reference.

**FC security gate:** accept this finding list → then `fc-code-review-prompt.md`.

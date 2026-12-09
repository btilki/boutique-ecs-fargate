# Operations

Day-2 guide for the **boutique-ecs-fargate** reference platform. This page explains **how to operate** when a `ref` stack exists. For step-by-step symptom fixes, use [`docs/runbooks/`](runbooks/README.md).

**Current state:** The closed reference architecture was **torn down**, so there is no live ECS cluster or ALB. The steps below describe the intended lifecycle. To build again, start with [getting-started](guides/getting-started.md) and [setup 01–14](guides/setup/README.md). Phase map: [implementation plan](guides/implementation-plan.md).

Related: [architecture](architecture.md) · [security](security.md) · [guides/deployment.md](guides/deployment.md).

CloudWatch-first ops for env `ref` (setup topic 11). Deep SRE (SLO catalogs, game days) stays in boutique-gke-sre.

## Day-2 overview

**In the repo**

| Topic | How it works |
|-------|----------------|
| Who deploys | GitHub Actions assumes the deploy OIDC role and updates ECS services ([ADR-0002](adr/0002-ci-deploys-unlike-eks-gitops.md)) |
| Environment | One account / region; single env `ref` under `terraform/envs/ref/` |
| Discovery | Service Connect + Cloud Map ([ADR-0003](adr/0003-service-connect.md)) |
| Frontend promote | Native **BLUE_GREEN** with dual target groups ([ADR-0004](adr/0004-blue-green-native-vs-codedeploy.md)) |
| Other services | Rolling update + circuit breaker |
| Scaling | CPU target tracking 70% (min 1 / max 2) on Boutique services |

**Daily rhythm:** Merge or dispatch workflows, confirm Actions green, check ALB target health and ECS running count, skim the CloudWatch dashboard, then use runbooks if something breaks.

**CI note:** Build-scan-push and deploy need a live AWS foundation (OIDC roles, ECR, cluster). After teardown those jobs fail until you rebuild.

## Deploy and promote

Short path only—detail in [guides/deployment.md](guides/deployment.md).

1. **Images:** Build or retag into project ECR, scan (Trivy), push digest / immutable tag — `build-scan-push.yml`.
2. **Pin:** Update `services/images.yaml` (and tfvars image inputs as needed) with the digest or immutable tag.
3. **Deploy:** `deploy.yml` registers a new task definition revision and updates the service (rolling default).
4. **Frontend:** Native blue/green shifts listener weights across dual target groups; wait for bake / stability.
5. **Confirm:** ALB healthy hosts, storefront HTTPS 200, Actions job green, new revision visible in ECS.

**Do not:** Commit long-lived AWS keys to GitHub. Do not treat `:latest` as the pin. Do not leave ALB/NAT running “for later” after proof—use teardown.

## Rollback

Prefer a **previous task definition revision** (or a known-good image pin + redeploy) over one-off Console edits that never land in Git/tfvars.

| Situation | Short action | More steps |
|-----------|--------------|------------|
| Bad rolling revision | Redeploy previous revision / pin | [deploy-rolling.md](runbooks/deploy-rolling.md) · [upgrade-images.md](runbooks/upgrade-images.md) |
| Bad frontend blue/green | Abort / shift weight back; roll to prior revision | [rollback-blue-green.md](runbooks/rollback-blue-green.md) |
| Image scan blocks push | Fix findings or document ignore risk | [security](security.md#supply-chain) · topic 08 |
| OIDC / PassRole failure | Fix trust `sub` or deploy policy | topic 09 · [security](security.md#identity-and-access) |

After rollback, confirm the running task definition matches the intended pin and that ALB targets are healthy.

## Observability

**In the repo** (setup topic 11)

| Piece | Location |
|-------|----------|
| Logs | CloudWatch log groups `/ecs/boutique-ecs-fargate/*` (**365-day** retention; CMK skipped — see `.checkov.yaml`) |
| Metrics | Container Insights + ALB / ECS metrics |
| Alarms | Five metric alarms (ALB 5xx / latency / unhealthy on primary TG; frontend CPU / memory); **no SNS** in `ref` |
| Dashboard | `boutique-ecs-fargate-ref` |
| Scaling signal | CPU autoscaling 70% (min 1 / max 2) |

**In this reference:** Console + dashboard triage only—no PagerDuty or other paging SaaS in the tree. Alarm test proof: **O01**.

**Triage order:** Dashboard / alarms → ECS service events → task stopped reason → ALB target health → Actions run → Service Connect bindings.

## Incident response

A light flow for a single-env reference—not a full incident program.

1. **Classify:** User-facing (ALB/TLS), deploy (Actions / revision), discovery (Service Connect), capacity (CPU/placement), or monitoring (missing metrics).
2. **Stop the bleed:** Pause bad deploys; roll back frontend BG or prior revision before deep debug.
3. **Trust pins + state:** Compare `services/images.yaml` / tfvars to the running task definition. Use Console/CLI to **read**; lasting fixes belong in Terraform, pins, or workflows.
4. **Collect evidence:** Actions run URL, task definition revision, ALB target health, CloudWatch alarm history, service events.
5. **Where to go next:** [incident-restore.md](runbooks/incident-restore.md) · [alarm-triage.md](runbooks/alarm-triage.md) · [rotate-tls-secrets.md](runbooks/rotate-tls-secrets.md).

Identity and supply chain during incidents: [security](security.md).

## Disaster recovery / rebuild

**After teardown:** Terraform-managed AWS objects from the reference run are **gone** unless you recreate them. Recovery means **rebuild from Git**, not failover to a warm standby.

| Phase | Entry |
|-------|--------|
| Stand up AWS foundation | [setup 01–14](guides/setup/README.md) · overview [getting-started](guides/getting-started.md) |
| Network / OIDC / ECR | Topics 03–04 |
| Edge + secrets + services | Topics 05–07 |
| CI build + deploy + BG | Topics 08–10 |
| Observability + hardening + proof | Topics 11–13 |
| Tear down again | Topic 14 · [teardown runbook](runbooks/teardown.md) |

**Design intent:** Remote state in S3 (`backend.hcl.example`). Keep backend access safe separately. Destroy order is in the teardown runbook / topic 14.

This reference project does **not** claim RTO/RPO numbers.

## Runbooks index

Use these for **commands and ordered checks**. For rebuild order, prefer [setup](guides/setup/README.md).

| Runbook | One-line description |
|---------|----------------------|
| [`runbooks/README.md`](runbooks/README.md) | Index table |
| [`runbooks/deploy-rolling.md`](runbooks/deploy-rolling.md) | OIDC rolling deploy / promote |
| [`runbooks/upgrade-images.md`](runbooks/upgrade-images.md) | Build-scan-push → pin → deploy |
| [`runbooks/scale-cpu.md`](runbooks/scale-cpu.md) | CPU autoscaling (70%, min 1 / max 2) |
| [`runbooks/rotate-tls-secrets.md`](runbooks/rotate-tls-secrets.md) | ACM/DNS Path B + Secrets Manager rotation |
| [`runbooks/alarm-triage.md`](runbooks/alarm-triage.md) | ALB / ECS CloudWatch alarms |
| [`runbooks/incident-restore.md`](runbooks/incident-restore.md) | Restore storefront / core path |
| [`runbooks/rollback-blue-green.md`](runbooks/rollback-blue-green.md) | Frontend revision / BG rollback |
| [`runbooks/teardown.md`](runbooks/teardown.md) | Ordered destroy (topic 14) |

Do not copy full runbook steps into this page—keep procedures in the runbook files.

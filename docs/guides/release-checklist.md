# Release checklist

Use with [release.md](release.md). Tick only with evidence.

## Repo cut (`vX.Y.Z`)

- [ ] `main` green for relevant Actions
- [ ] `make test` OK
- [ ] `make checkov` OK (or `ci-terraform` Checkov green)
- [ ] Changelog notes drafted (template in release.md)
- [ ] Annotated tag pushed
- [ ] GitHub Release published (optional)

## Image + deploy (when `ref` is live)

- [ ] `build-scan-push` green; digests recorded
- [ ] `services/images.yaml` updated and committed
- [ ] `deploy` green (target services)
- [ ] Frontend revision / BG as required
- [ ] Smoke: HTTPS + cart/checkout (topic 13)
- [ ] Alarms OK on `boutique-ecs-fargate-ref`

## Rollback ready

- [ ] Previous task definition revision noted
- [ ] Previous image digest noted
- [ ] [rollback-blue-green](../runbooks/rollback-blue-green.md) linked in the Release notes

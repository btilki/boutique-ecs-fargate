# Documentation standards

B2 technical English. Frame as a **reference** project. Local Cursor rules (if present under `.cursor/rules/`) reinforce voice and Boutique series layout — they are not published with the repo.

## Principles

- Teach **what / why / how / fail modes**.
- Prefer short paragraphs and exact commands.
- Use placeholders like `<AWS_REGION>`, `<HOSTNAME>`, `<IMAGE_DIGEST>` — never invent account IDs, digests, or versions.
- Pin tools from project context or mark `TBD (look up)`.
- Link with **relative** paths.
- Use Mermaid when a diagram teaches a flow; keep the source next to proof PNGs when exported.
- If chat and `docs/guides/setup/` disagree after Setup exists, **setup wins**.

## Audiences

| Audience | Expects |
|----------|---------|
| Beginner | Where to start, rebuild overview, README |
| Builder | Setup topics, deployment, Terraform/services paths |
| Operator | Operations, runbooks, alarms, teardown |
| Maintainer | ADRs, traceability, standards, inventory |

## Binding rule — Setup topic shape

Every `docs/guides/setup/NN-*.md` authored in Setup Phase B **must** follow [`guides/universal-guide-template.md`](guides/universal-guide-template.md) (same section headings). Do not invent a second setup-only template.

## File ownership

| Area | Owner |
|------|--------|
| `docs/guides/setup/**` | Setup Guide prompt only |
| Architecture narrative | Architecture prompt |
| Root README | README prompt |
| Standards, catalog, non-setup stubs, traceability | Documentation prompt |

## Short templates

### ADR (series style)

```markdown
# ADR-NNNN: Title

- Status: Proposed | Accepted | Superseded
- Date: YYYY-MM-DD

## Context
## Decision
## Alternatives
## Consequences
## References
```

### Operations runbook outline

```markdown
# Runbook: <name>

## Symptoms
## Impact
## Immediate actions
## Diagnosis
## Mitigation / rollback
## Prevention
## Related alarms / links
```

### Troubleshooting entry

```markdown
## <Symptom>

**Likely causes:** …
**Checks:** exact commands …
**Expected:** …
**Fix:** …
**When to escalate:** …
```

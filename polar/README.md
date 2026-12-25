# Rules for Polar

43 of the 47 rules quote Polar's own instructions, checked against commit [`5c34d7cf9f2c`](https://github.com/polarsource/polar/tree/5c34d7cf9f2ce530fd6e608085dee197be05e3c2). A comment above each
rule links the line. `endpoint-auth`, `backoffice-router`, `no-deleted-tests` and `no-weakened-tests` are general rules.

Sources: `AGENTS.md`, `server/AGENTS.md`, the review skills in `.agents/skills`, `adr/`.

| File | Protects |
|---|---|
| `layout.lp` | where jobs, authenticators, repositories, models and imports go |
| `data.lp`, `repository_*.lp`, `session_commit.lp` | queries, sessions, org scoping, relationships, secrets |
| `endpoint_auth.lp`, `api.lp` | authentication, schemas, errors, breaking changes |
| `tasks.lp` | queued jobs, priorities, locks, logging, scope rollout |
| `test_integrity.lp`, `test_style.lp` | tests that mean something and stay that way |
| `quality.lp` | copies and dead code |
| `_fastapi.lp`, `_polar.lp` | shared vocabulary, no rules |

`public_endpoints.lp` is policy for a human to own.

## Not converted

- **Procedures**: commands, environments, opening PRs, rebasing migrations, splitting a change over deploys.
- **Judgement**: comments that restate code, over-engineering, near-duplicate tests, "keep validators minimal",
  whether a field should be public, whether a price path handles free products, most of `billing-review`.
- **Already enforced by types or CI**: response models matching ORM objects, migration rules (ADR-0006).
- **Possible, not done**: webhook pairs (ADR-0011), prompt minimisation (ADR-0012), KMS keys (ADR-0010),
  redundant `flush()`, errors that share a status code on one route, migration files.
- **TypeScript** (`clients/AGENTS.md`): grasp reads TypeScript, but this pack only covers the Python server.

## Looser or stricter than the prose

- `high-priority-is-checkout` flags payment webhooks too; accept the legitimate ones in the baseline.
- `no-private-test-helpers` and `tests-in-classes` only warn: the codebase itself breaks them hundreds of times.
- `secrets-encrypted` goes by column name, so a hashed value stored in a column called `token` is reported.
- Polar's `# lint-skip` comments are ignored on purpose: an agent could write one. Use the baseline.

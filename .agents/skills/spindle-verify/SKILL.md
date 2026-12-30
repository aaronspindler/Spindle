---
name: spindle-verify
description: Select and run Spindle's local checks after changes and map the results to acceptance criteria before handoff.
---

# Verify a Spindle change

Inspect the final diff, including relevant new files. Match it to
[the actual targets](../../../Makefile) and [testing guidance](../../../docs/development/testing.md).
For read-only requests, inspect existing evidence only. Make can create
`.env`, build images or start PostgreSQL.

1. Run focused checks first, such as `make docs` for local links or
   `make test TESTS=spindle.core.tests.DatabaseTests` for the database path.
   Use the changed app's test label. For agent changes, check
   [discovery](../../../docs/development/agents.md#checking-discovery).
2. Exercise any behavior outside the suite. Examples include a migration
   upgrade on a disposable database, a replay after restart with an original
   hash comparison, or the [interface checks](../../../DESIGN.md#review-before-shipping-a-surface).
   Use synthetic data and preserve volumes.
3. Run `make check` before handoff. Inspect the scoped diff for private data
   and whitespace errors. Before committing, review `git diff --cached` and
   run `make secrets`. The scanner omits unstaged and untracked changes.
4. Report commands, results and gaps against the requested outcome. Recheck
   affected evidence after fixes. Keep local, hosted CI and manual results
   distinct. Verification gives no authority to deploy or publish.

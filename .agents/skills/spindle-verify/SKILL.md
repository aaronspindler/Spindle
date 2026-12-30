---
name: spindle-verify
description: Select and run Spindle's local checks after changes and map the results to acceptance criteria before handoff.
---

# Verify a Spindle change

Start with the intended comparison and changed paths, including new files.
Keep unrelated or potentially private content out of tool output. Match the
scope to [the targets](../../../Makefile) and [testing guide](../../../docs/development/testing.md).
For a read-only request, report existing evidence and proposed checks, then
stop. Make can create `.env`, build images or start PostgreSQL.

1. Run focused checks first, such as `make docs` for local links or
   `make test TESTS=spindle.core.tests.DatabaseTests` for the database path.
   Use the changed app's test label. For agent changes, check
   [discovery](../../../docs/development/agents.md#checking-discovery).
2. Exercise affected paths with synthetic data. Try [setup changes](../../../docs/deployment/configuration.md)
   with defaults and test upgrades on an isolated stack. For storage changes,
   compare original hashes after restart and replay. Preserve volumes.
   For [UI changes](../../../DESIGN.md#review-before-shipping-a-surface),
   follow an error and retry at phone width. Check focus, retained input
   and the saved result. Verify local work with optional integrations off.
3. Run `make check` before handoff. Before committing, screen staged paths
   and run `make secrets`. Keep uncertain files for private review. For safe,
   in-scope files, run `git diff --cached --check -- <path>` for whitespace
   and inspect `git diff --cached -- <path>`. Review unstaged and untracked
   work separately. The scanner omits both.
4. Report commands, results and gaps against the requested outcome. Recheck
   affected evidence after fixes. Keep local, hosted CI and manual results
   distinct. Verification gives no authority to deploy or publish.

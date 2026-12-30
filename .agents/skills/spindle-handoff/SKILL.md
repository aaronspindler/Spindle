---
name: spindle-handoff
description: Draft a Spindle pull request title and review summary from the scoped diff and observed checks, without publishing.
---

# Draft a Spindle handoff

Confirm the intended base and head. Separate committed work from staged,
unstaged and relevant new files. For a PR, check both revisions against
GitHub and identify stale CI or review evidence. Exclude unrelated changes.

Write a short imperative title and fill the
[PR template](../../../.github/pull_request_template.md) using the
[contribution guide](../../../CONTRIBUTING.md#request-review).

- Lead with what the writer or contributor can do. For UI changes, describe
  the main action and how to resume after a failure. Link a matching issue
  if one exists. Pair acceptance checks with evidence or open gaps.
- Call out any extra setup, upgrades or backup steps for a self-hoster.
  Cover changes to ownership, storage, compatibility, retries, recovery
  and disclosure. Distinguish implemented behavior from plans.
- Include actual commands and results. Leave unsupported checkboxes empty.
  Separate local results, hosted checks and manual device or vault evidence.

Return only draft text. Use synthetic examples and omit private records,
credentials, raw logs and conversation history. Do not change Git, post
comments, resolve threads, open a PR or deploy as part of drafting.

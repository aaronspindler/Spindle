# Spindle skills and reviewers

These optional Codex tools live in the checkout. They use the same
[contributor workflow](../../CONTRIBUTING.md) as a manual change.
The `spindle` prefix keeps them distinct from personal tools.

## Choose a skill

Mention a skill by name or let Codex select one for the task. Each works
independently. For example, ask “Use `$spindle-plan` to scope issue #1 and
show how to demonstrate recovery after restart. Keep this read-only.”

| Skill | When to use it |
| --- | --- |
| [`$spindle-plan`](../../.agents/skills/spindle-plan/SKILL.md) | Map a request to a bounded change and its acceptance evidence. |
| [`$spindle-tests`](../../.agents/skills/spindle-tests/SKILL.md) | Add a regression test for a specific failure in the owning Django app. |
| [`$spindle-verify`](../../.agents/skills/spindle-verify/SKILL.md) | Run relevant local checks and identify missing evidence. |
| [`$spindle-handoff`](../../.agents/skills/spindle-handoff/SKILL.md) | Draft a title and PR description without publishing. |

## Ask for an independent review

Name a role and give it a narrow question. For example, “Ask
`spindle_test_gap` which readiness failure the changed tests would miss.”

| Role | What it investigates |
| --- | --- |
| [`spindle_reviewer`](../../.codex/agents/spindle_reviewer.toml) | Regressions, owner access and recovery using the [review guide](../../REVIEW.md). |
| [`spindle_test_gap`](../../.codex/agents/spindle_test_gap.toml) | One missing assertion, where to add it and how to exercise it. |
| [`spindle_docs`](../../.codex/agents/spindle_docs.toml) | Claims that disagree with the code, commands or current roadmap. |
| [`spindle_visual_qa`](../../.codex/agents/spindle_visual_qa.toml) | Phone layout, keyboard access, themes and error recovery using synthetic evidence. |
| [`spindle_simplicity_reviewer`](../../.codex/agents/spindle_simplicity_reviewer.toml) | Avoidable complexity in the final diff and the smallest safe simplification. |

Reviewers report findings to the parent. Read-only is a duty in their
instructions. They inherit the parent session's permissions, so restrict
access there when needed. If a role is unavailable, use the linked
instructions directly and identify any checks you could not perform.

## Checking discovery

Keep the tables and linked definitions together when renaming a tool.
Run `make docs` to check the links. With the Codex CLI, start a fresh
session in a trusted checkout and check the skill names in `/skills`.
For a local check without a model turn, run this from the repository root.

```sh
codex debug prompt-input | grep -oE 'spindle_[a-z_]+: \{|spindle-[a-z-]+/SKILL\.md' | sort -u
```

Compare the results with both tables. Keep the unfiltered prompt private.
Discovery verifies what the client loaded. It cannot establish that a
reviewer reached the right conclusion or that any project checks ran.

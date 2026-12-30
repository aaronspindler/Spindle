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

Reviewers report findings to the parent. Their instructions require
read-only work. They inherit the parent session's permissions, so
restrict access there when needed.

## Checking discovery

Keep both tables and their definitions together when renaming a tool.
Run `make docs` to check links. From the repository root, use Python 3.12
to check each reviewer's registered name against its file. Swapping two
names would leave the list of available roles unchanged.

```sh
python3 - <<'PY'
import tomllib
from pathlib import Path

roles = sorted(Path(".codex/agents").glob("*.toml"))
if not roles:
    raise SystemExit("No reviewer files found. Run from the repository root.")
for path in roles:
    if tomllib.loads(path.read_text())["name"] != path.stem:
        raise SystemExit(f"Expected role {path.stem} in {path}")
PY
```

Start a fresh Codex session in a trusted checkout and check the skills in
`/skills`. To list matching names without a model turn, run the following
from the repository root. Keep the unfiltered prompt private.

```sh
codex debug prompt-input | grep -oE 'spindle_[a-z_]+: \{|spindle-[a-z-]+/SKILL\.md' | sort -u
```

Compare the results with both tables. To test invocation, ask the
readiness question above and confirm the named reviewer returns evidence.
If an ephemeral session reports `no rollout found`, give the reviewer a
self-contained task with `fork_turns="none"` or retry in a normal session.
If delegation is unavailable, apply the linked instructions directly and
report the fallback.

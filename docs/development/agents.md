# Spindle skills and reviewers

Start with [Keep Spindle simple](../../AGENTS.md#keep-spindle-simple).
These optional Codex tools follow the [contributor workflow](../../CONTRIBUTING.md).
Use only the ones that help answer a specific question.

For example, suppose the connection drops just after Spindle saves a photo.
The writer should be able to retry from the same notebook and page, see
one saved scan and reopen it. A Django form, PostgreSQL and private local
storage are enough. That flow needs no queue, model setup or vault connection.

## Choose a skill

Mention a skill by name or let Codex select one. For example, “Use
`$spindle-plan` to find the simplest way to meet #1 on one host. Show how
to verify the photo survives a restart. Keep this read-only.”

| Skill | When to use it |
| --- | --- |
| [`$spindle-plan`](../../.agents/skills/spindle-plan/SKILL.md) | Find the smallest complete change and what it takes to run. |
| [`$spindle-tests`](../../.agents/skills/spindle-tests/SKILL.md) | Add a focused regression test for an observable failure. |
| [`$spindle-verify`](../../.agents/skills/spindle-verify/SKILL.md) | Run local checks and follow the changed task through recovery. |
| [`$spindle-handoff`](../../.agents/skills/spindle-handoff/SKILL.md) | Draft PR text covering outcomes, setup changes and evidence without publishing. |

## Ask for an independent review

Name a role and give it a narrow question. For example, “Ask
`spindle_test_gap` which readiness failure the changed tests would miss.”

| Role | What it investigates |
| --- | --- |
| [`spindle_reviewer`](../../.codex/agents/spindle_reviewer.toml) | Regressions, owner access and recovery using the [review guide](../../REVIEW.md). |
| [`spindle_test_gap`](../../.codex/agents/spindle_test_gap.toml) | One missing assertion, where to add it and how to exercise it. |
| [`spindle_docs`](../../.codex/agents/spindle_docs.toml) | Misleading setup steps or claims that disagree with code or plans. |
| [`spindle_visual_qa`](../../.codex/agents/spindle_visual_qa.toml) | Readability, focus, clear actions and continuity through errors on phone and desktop. |
| [`spindle_simplicity_reviewer`](../../.codex/agents/spindle_simplicity_reviewer.toml) | Code, setup or writer steps the change could safely omit. |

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

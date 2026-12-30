# Contributing to Spindle

Start with the [roadmap](docs/roadmap.md) and
[open issues](https://github.com/aaronspindler/Spindle/issues). Reproduce a
bug or identify the paper workflow a change improves. Extend an existing
issue when it already covers the work. Keep the issue's acceptance checks
visible, including the less convenient failure paths. Use
[private reporting](SECURITY.md) for vulnerabilities.

## Work locally

1. Read the [setup guide](docs/development/getting-started.md) and
   [coding standards](docs/development/coding-standards.md). For UI work
   open the [design guide](DESIGN.md). For substantial changes use a
   [plan](docs/plans/README.md) and record durable
   [decisions](docs/decisions/README.md).
2. Branch from the intended base. Keep unrelated changes separate. Prefer
   small commits with an imperative subject explaining the outcome. Include
   related migrations, lockfile changes, tests and documentation.
3. Use synthetic data. Never add real photos, transcripts, model responses,
   credentials, database dumps or personal vault files to Git, logs or a
   report. Review every staged file, including generated files.
4. Run the relevant [tests](docs/development/testing.md), then `make check`.
   Inspect `git diff --cached` locally and run `make secrets` after staging.
   A scanner cannot recognize every piece of private information.

## Request review

Use the [review guide](REVIEW.md) to check the diff. The
[project skills and reviewers](docs/development/agents.md) are optional.

Explain the change from the writer's perspective, link the issue and map
its acceptance checks to evidence. Report failures and skipped checks.
Describe rollback and data recovery for changes to persistent state. Use
synthetic examples for visual evidence. Update the [documentation index](docs/README.md)
and [changelog](CHANGELOG.md) for new guidance and user-visible changes.

Keep reviews focused on behavior, scope, maintainability and preservation.
Do not bundle refactors, unrelated upgrades or a release into a feature
change. The [source-available license](LICENSE) applies to the repository.

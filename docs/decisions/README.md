# Architecture decisions

Read the [architecture overview](../architecture.md) for how the pieces fit.
These records explain why particular constraints should survive a refactor.

| Record | Decision | Status |
| --- | --- | --- |
| [0001](0001-architecture.md) | One self-hosted Django application with progressive enhancement | Accepted |
| [0002](0002-archive.md) | Independent page, image, revision and note identities | Accepted |
| [0003](0003-processing-and-discovery.md) | Optional providers and PostgreSQL for discovery | Accepted |
| [0004](0004-portable-markdown.md) | Protected one-way Markdown export | Accepted |

Accepted means the direction is agreed for engineering work. Check the
[roadmap](../roadmap.md) and code for implementation status.

Add a numbered record using the [template](template.md) for changes that
constrain future storage, privacy, interfaces or operations. Start at
**Proposed**, link the motivating issue or evidence and review the consequences
with the change. On acceptance update this index and the owning guide.
Mark an abandoned proposal **Rejected**. Replace an accepted decision with a
new record and link both directions using **Superseded by**. Keep the history.
Routine library updates and individual classes need no record.

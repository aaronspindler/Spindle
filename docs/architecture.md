# Spindle architecture

The first design test is simple. If a handwriting model goes away or a vault
disappears, a writer should still be able to reopen the original and read the
last correction.

## Today

The [development stack](../compose.yaml) runs one Django 5.2 project
on Python 3.12 with PostgreSQL 16. The
[initial migration](../spindle/core/migrations/0001_enable_vector.py) enables
pgvector. The database holds Django's own records. There are no notebook
models, upload endpoints, AI services, vault mounts or search indexes.

[URLs](../spindle/urls.py) lead to the development page at `/`, the Django
admin at `/admin/` and readiness at `/health/`. The
[readiness query](../spindle/core/views.py) checks for the extension. A 200
response says nothing about storage durability, background jobs or production
readiness. The page can explain an unavailable database while the probe
returns 503.

## Accepted boundaries

Keep one Django codebase and one relational database. Add a domain only when
an issue needs a caller. These are ownership boundaries within the monolith.
An app can initially cover several closely related operations.

| Boundary | Owns | Should never do |
| --- | --- | --- |
| Capture | Owner, notebook, page order, scans and private storage | Treat a label, QR code or path as permission |
| Review | Attempts, text revisions and explicit approval | Let a decoder, model or export replace a correction |
| Processing | Durable work, bounded retries, provider calls | Hold a database lock through inference |
| Discovery | Passages, search and graph evidence | Promote guesses to the writer's text |
| Export | Destination, last publication and conflict detection | Treat an external edit as disposable |
| Django project and core | Settings, routing, admin and readiness | Accumulate unrelated business rules |

Use ordinary Django forms, templates and views. Keep transactions close to
the records they protect. Give each multi-step operation one clear owner.
A worker can call the same code later. See the [decision records](decisions/README.md)
for alternatives and conditions for revisiting these choices.

## Proposed flow

Solid paths show the manual slice. Dashed paths illustrate later, independent
work. None of the notebook flow is implemented.

```mermaid
flowchart TD
    Phone[Signed-in browser] --> Capture
    Capture --> Files[(Private originals)]
    Capture --> DB[(PostgreSQL)]
    Files --> Review[Review in Django]
    DB --> Review
    Review -->|Approve| DB
    DB -->|Approved revision| Export
    Files -->|Original copy| Export
    Export -->|Check then publish| Vault[Optional local vault]
    Files -.-> Worker[Recognition worker]
    Worker -.->|Draft| Review
    DB -.->|Approved passages| Discovery[Text, vector and graph queries]
```

- Start with the [first vertical slice](plans/first-vertical-slice.md) and the
  [domain model and data ownership](architecture/domain-model.md).
- Follow [security and privacy](architecture/security-and-privacy.md) across
  boundaries. Check the [recovery plan](deployment/backup-and-restore.md)
  before adding persistent files.
- [Processing](architecture/processing-pipeline.md) and
  [model evaluation](architecture/ai-providers.md) define the draft path.
- [Search and relationships](architecture/search-and-retrieval.md) and
  [Markdown export](architecture/obsidian-integration.md) consume reviewed
  sources independently. An integration outage cannot block local work.

## Lessons from related projects

These are design references. No implementation, prompts or assets are
incorporated from them.

| Reference | Observation and choice for Spindle |
| --- | --- |
| [Paperless-ngx](https://docs.paperless-ngx.com/usage/) | Keeping source documents alongside processed copies makes OCR reversible. Keep every accepted photo even when a display copy is easier to read. |
| [Immich](https://docs.immich.app/administration/backup-and-restore/) | Photo files and database metadata need coordinated recovery. Test restoration of their associations as well as their bytes. |
| [Atomic](https://github.com/kenforthewin/atomic) | Connected units of knowledge and separate model tasks suggest a role for logical notes. Preserve paper order even when ideas are reorganized. |
| [Mycelium Mind](https://github.com/pkcpkc/mycelium-mind) | Its compiled Markdown and graph views illustrate the value of navigable files. Limit regeneration to identifiable content the writer can inspect. |
| [Project Mnemosyne](https://github.com/Simmak7/project-Mnemosyne) | Combining lexical and vector retrieval is useful for mixed material. Evaluate them separately against handwritten names and remembered ideas first. |
| [Smart Connections](https://github.com/brianpetro/obsidian-smart-connections) | Local related excerpts can explain why two passages belong together. Show that evidence inside Spindle even without Obsidian. |

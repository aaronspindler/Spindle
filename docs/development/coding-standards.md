# Engineering conventions

Follow the [architecture](../architecture.md) and existing Django patterns.
Use the smallest change that preserves the writer's ability to recover their work.

## Python and Django

- Use the selected Python 3.12 toolchain, 100-column Ruff formatting, standard
  types and explicit return types. Prefer concrete values. Validate untyped
  input at the edge. Narrow exceptions to failures the caller can handle.
  Avoid broad type suppressions. Explain any unavoidable local exception.
- Keep ordinary Django field declarations. The django-stubs plugin loads
  settings and the app registry to infer model and manager types. Keep imports
  and app startup free of database queries, network calls and file writes.
- Keep request parsing, method checks, authentication and response rendering
  in views. Use Django forms for validation and the ORM for data access.
  Scope lookups to the authorized owner before selecting an object. Check
  nested relationships too. Keep state changes behind CSRF-protected writes.
- Put a multi-step operation such as accepting a scan in the owning domain.
  Pass explicit inputs and return a clear result. Prefer a small function
  before a service class. Use a query set for reusable selection logic.
  Avoid signal chains, generic repository layers and duplicate serializers.
- Use timezone-aware timestamps. Keep user labels separate from stable IDs.
  Log an operational outcome without query strings, original paths, text,
  raw provider errors or secrets. See [privacy](../architecture/security-and-privacy.md).

## Database changes

1. Define ownership, identity and invariants before a model. Enforce uniqueness
   and referential integrity in PostgreSQL. A form check alone cannot resolve
   two simultaneous uploads. Use bound parameters for necessary SQL.
2. Limit atomic transactions to related database writes. Handle conflicts
   explicitly. Keep network calls and large file work outside locks. Verify
   recovery after a failed file publication or a lost worker notification.
3. Run `make makemigrations`, inspect operations, dependencies, locking and
   reversibility, then `make migrate` in a disposable development database.
   Commit model and migration together. Keep previously applied history
   intact. Use historical models in data migrations.
4. Test a fresh schema and the upgrade from the prior state. Stage incompatible
   changes across releases when older code could still run. Require a
   recoverable backup and explicit authorization before destructive operations.
   Reject rollback plans that discard user content.
5. Measure slow queries with representative synthetic data before adding
   indexes or services. Include owner filtering in the query plan. Test the
   actual PostgreSQL functions and pgvector operators used.

## Frontend

Read [DESIGN.md](../../DESIGN.md) before editing templates or CSS. Use semantic
HTML, Django templates, native controls and locally served assets. Keep forms
usable without client script. Prefer built-in escaping, preserve whitespace in
transcriptions and avoid marking user or model content as safe HTML. A failed
submit must retain the input and identify the problem in text.

Use the [component sheet](../design/index.html) to check tokens, spacing,
light and dark surfaces and focus. Test the actual flow at phone width and
with a keyboard. If introducing partial updates, preserve focus, URL history
and accessible announcements. Keep styling and data access out of each other.
The [image build allowlist](../../.dockerignore) includes Python, HTML and
CSS under `spindle/`. Review it when adding a new asset type. The live
source mount can hide missing image inputs.

## Dependencies and maintenance

Use `uv add` for a needed runtime library or `uv add --dev` for a development
tool, followed by the package name. Review direct and transitive changes in
`pyproject.toml` and `uv.lock`. Use `uv sync --locked` to reproduce a checkout.
Keep the Docker uv version compatible with the lock. Prefer a maintained
library for decoding, validation and other commodity work. Evaluate license,
size, supported platforms, update path and offline operation before adoption.

Dependabot proposes weekly checks for uv, Actions, Docker and Compose.
Review major versions, compatibility and digests explicitly. Treat a
PostgreSQL major upgrade as a migration. Verify new image references support
the intended platforms. Review the separately pinned Gitleaks image in the
Makefile when updating tools. CI has read-only repository permission. Keep
workflow dependencies pinned and avoid exposing checkout credentials.

The [decision log](../decisions/README.md) records consequential trade-offs.
Use it when changing the deployment shape, archive authority, trust model or
portable file contract. Keep commands in the [setup guide](getting-started.md)
accurate and add tests for changed behavior.

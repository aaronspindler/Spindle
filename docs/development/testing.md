# Testing Spindle

Use Django's built-in test runner. `make test` starts a disposable web
container with PostgreSQL. Django creates and destroys a separate test
database. Never point the runner at an installation with personal data.
The development database can remain running afterwards.

## Checks that exist

- `make test TESTS=spindle.core.tests.ConfigurationTests` runs fast
  [configuration and failure tests](../../spindle/core/tests.py).
  `make test TESTS=spindle.core.tests.DatabaseTests` exercises the real
  migration, vector distance, page and readiness responses.
- `make check` runs [the check script](../../scripts/check) inside the locked
  development image. It checks uv lock consistency, Ruff lint and format,
  strict mypy, local Markdown links with rumdl, Django checks, migration drift
  and the Django suite with coverage. Coverage reports missing statements and
  branches. Test modules and migrations are excluded from the percentage.
  Review untested behavior without optimizing for a number.
- `make docs` checks local file and heading targets offline. Verify changed
  external URLs in a browser and render changed Mermaid diagrams. Check
  links and stylesheets in the [offline preview](../design/index.html)
  separately. Automated link checks do not test HTTP destinations.
- `make secrets` uses a network-disabled scanner for Git history and staged
  changes. Review the diff yourself, especially new media. The
  [workflow](../../.github/workflows/ci.yml) runs the scan on a full checkout,
  builds and waits for the stack with `make up` and runs `make check` on pull
  requests and pushes to main. Only the disposable CI volume is removed.
  No project hooks run automatically on commit. The same explicit commands
  work for human and agent contributors without installing a hook runner.

## Choosing a test

Use a focused regression test for each new failure mode. Start in the owning
app's `tests.py`. Split into a `tests/` package by behavior once navigation
becomes difficult. Name the condition and observable outcome.

- Use `SimpleTestCase` for pure validation, adapters and rendering without
  database access. Use `TestCase` for persisted state, requests, constraints
  and query counts. Use `TransactionTestCase` when real commits, competing
  connections or locks matter. Use independent connections to reproduce races.
- Build small synthetic records in the test or `setUpTestData`. Introduce
  a local factory when setups repeat. Prefer readable examples over fixture
  dumps. Keep fixtures deterministic, including clocks, random inputs and
  IDs where the expected bytes depend on them.
- Isolate each filesystem test with `TemporaryDirectory` and override storage
  roots for the test. Generate images and PDFs from invented text. Never use
  a personal vault or real notebook. Use fakes at the provider boundary and
  test infrastructure such as PostgreSQL where its behavior is under test.

## Expectations as capabilities land

| Boundary | Exercise | Assert |
| --- | --- | --- |
| Browser or future API | Real Django client, CSRF enforcement, invalid payloads, anonymous and second-owner requests | Correct status, safe response, no unauthorized read or write |
| Capture and image handling | Generated JPEG/PNG, orientation, truncation, pixel and byte limits, unsupported type, interrupted write | Exact original hash, bounded decoding and recoverable failure |
| Retry and restart | Same request twice, competing uploads, second photo, container recreation with volumes | One logical result per replay, distinct scans retained and readable |
| Review | Two tabs, manual correction, stale machine output, rescan | Approved value and history survive without implicit replacement |
| Jobs and providers | Deterministic fake, timeout, malformed structure, delayed success, worker death and lease expiry | Bounded retries, visible failure, valid provenance and one publication |
| Retrieval | Known phrases, corrected names, fake vectors, forbidden passages, removed evidence | Fresh owner-scoped results, stable ordering and no duplicate pages |
| Export | Disposable vault, symlink, collision, interrupted write, rename, external edit, repeat export | Portable embeds, unchanged hashes and mtimes on no-op, recoverable versions |
| Recovery | Restore a consistent set on an isolated stack | Matching file digests, associations, permissions and approved revisions |

When interactive flows exist, add browser tests around the smallest complete
journey, starting with phone-width capture and review. Exercise real forms,
storage and PostgreSQL with local fakes for inference. Check focus, zoom,
themes and a no-script path. Keep manual device and disposable Obsidian checks
separate from CI. The [20-page pilot](../architecture/ai-providers.md) is a
private evaluation. No automated test may require paid inference, external
network services, a model download or an Obsidian client.

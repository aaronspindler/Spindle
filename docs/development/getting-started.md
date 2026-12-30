# Set up a development checkout

## Compose

Use a current Docker engine with Compose v2 or later supporting `--wait`,
GNU Make, a recent Git and OpenSSL. Start Docker first. The image supplies Python,
uv and the locked tools. You need no model, AI credentials or vault.

```sh
git clone https://github.com/aaronspindler/Spindle.git
cd Spindle
make up
make check
```

Already in a checkout? Start with `make up`. The first build and secret scan
need network access to fetch public dependencies. Tests use only local
fixtures and the project database.

Open the [development page](http://127.0.0.1:8000/). Expect “PostgreSQL and
pgvector are ready”. The [health probe](http://127.0.0.1:8000/health/)
returns HTTP 200 with `{"status": "ok"}` when the extension is available
or 503 with `{"status": "unavailable"}` on database failure or a missing
extension. The [admin](http://127.0.0.1:8000/admin/) is the standard Django
admin. Notebook screens are still at the design stage.

### Commands from the repository root

| Command | Effect |
| --- | --- |
| `make init` | Create a missing `.env` with owner-only permissions. Included in startup and checks. |
| `make up` | Build, start the database, migrate and wait for both services. Run again after environment, dependency or image changes. |
| `make logs` | Follow service logs. Ctrl+C stops following and leaves services running. |
| `make down` | Stop and remove the project containers and network. Retain the database volume. |
| `make admin` | Create a local superuser interactively in a running web container. |
| `make shell` | Open a Django shell in that container. Treat writes as persistent. |
| `make migrate` | Apply outstanding migrations to the development database. |
| `make makemigrations` | Generate migration files in the mounted source tree. Review them before applying. |
| `make test` | Run the Django suite. Narrow with `make test TESTS=spindle.core.tests.DatabaseTests`. |
| `make lint` | Run Ruff linting and check formatting without edits. |
| `make format` | Format Python files in the checkout. Check the diff. |
| `make typecheck` | Run strict mypy with the Django plugin. Compose supplies the settings environment. |
| `make docs` | Check local Markdown links, anchors and reference definitions offline. |
| `make check` | Verify the lock, Ruff, typing, documentation, Django configuration, migration consistency and tests with branch coverage. |
| `make secrets` | Scan local Git history and staged changes with Gitleaks. Review untracked and unstaged files yourself. |

The test and migration targets use disposable web containers and can start
the database. The lint, format, typing and docs targets skip dependencies.
`spindle/` is mounted for live development. Rebuild for files outside that
mount. Read [configuration](../deployment/configuration.md) before changing
ports, credentials or project names. See [testing](testing.md) for CI scope.

## Running on the host

Use the Python version selected by [.python-version](../../.python-version),
uv and a **separate local development** PostgreSQL 16 installation with
pgvector available. The role needs permission to create the test database
and enable the extension in it. Compose keeps its own database private.

Set `POSTGRES_PASSWORD` in the shell from a local secret source. Defaults are
database and role `spindle` at `127.0.0.1:5432`. Override host, port, name
or role as needed. Export a stable private `DJANGO_SECRET_KEY` or generate
one for this session. Keep secrets out of shell history. The mypy plugin
also imports Django settings and needs both variables. These commands use
the host database.

```sh
uv sync --locked
export DJANGO_SECRET_KEY="$(openssl rand -hex 48)"
uv run --locked python manage.py migrate
uv run --locked sh scripts/check
DJANGO_DEBUG=1 uv run --locked python manage.py runserver 127.0.0.1:8000
```

Ctrl+C stops the host server. Use a different port if Compose is running.
The host check covers the same in-project checks as `make check`. Docker
builds, container readiness and Git scanning need their own checks.

## Troubleshooting

- **Port collision.** Set `SPINDLE_PORT=8100` in the existing `.env`,
  rerun `make up` and use [that port](http://127.0.0.1:8100/).
- **Missing variable.** Check the names against [.env.example](../../.env.example)
  without posting values. `make init` leaves an existing file alone. Confirm
  that an exported shell variable is not overriding the intended value.
- **Database login fails.** Verify the Compose project name and original
  credentials. Restore matching credentials through a private channel.
  Never delete the volume to fix authentication.
- **Unhealthy web service.** Run `docker compose ps`, inspect `make logs`
  locally, then check migration errors, extension availability and database
  permissions. A failed startup migration can prevent the server from starting.
- **Lock mismatch.** Review `pyproject.toml`, regenerate with `uv lock` only
  for an intended dependency change and commit the lockfile with it. Rebuild
  before repeating the checks. Never remove `--locked` to get past a failure.

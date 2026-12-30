# Spindle

*Write on paper. Follow the thread.*

Spindle is a self-hosted companion for handwritten notebooks. The goal is to photograph a page, find it later by a phrase or an idea, and follow connections across notebooks in Obsidian. Each result should take you back to the original ink.

**Development status** — The Django project, development server, database migration, health check and tests are in place. Capture, handwriting recognition, Markdown export and related notes are planned. See the [roadmap](docs/roadmap.md) and [first implementation task](https://github.com/aaronspindler/Spindle/issues/1).

## Run locally

Use Docker with Compose v2 supporting `--wait`, Make and OpenSSL. The containers include the Python toolchain. You can start without an AI account, model weights or an Obsidian vault.

```sh
git clone https://github.com/aaronspindler/Spindle.git
cd Spindle
make up
```

Open [Spindle](http://127.0.0.1:8000/) and look for “PostgreSQL and pgvector are ready”. [The health endpoint](http://127.0.0.1:8000/health/) returns HTTP 200 once the database and vector extension are available. Otherwise it returns 503.

| Command | Purpose |
| --- | --- |
| `make up` | Generate a missing `.env`, build the development image, migrate and wait for both services |
| `make check` | Check the dependency lock, lint, formatting, Django configuration, migrations and tests |
| `make admin` | Create a local account for [Django admin](http://127.0.0.1:8000/admin/) after startup |
| `make logs` | Follow service logs |
| `make down` | Stop the stack and keep the database volume |

The web service binds to loopback. Postgres stays inside the Compose network. This stack uses Django’s development server with debugging enabled. Keep it off the public internet.

`make init` creates unique local credentials with owner-only file permissions. Keep this file with the database volume. Changing the password in `.env` alone will not update an initialized database. If port 8000 is busy, add `SPINDLE_PORT=8100` to `.env` and run `make up` again. See [the environment reference](.env.example).

## Development

Spindle is one Django 5.2 project with Python 3.12, PostgreSQL 16 and pgvector. The first migration enables the extension. The working tree under `spindle/` is mounted for live reload. Rebuild with `make up` after changing dependencies or the image. Run `make check` before pushing.

For a host-based setup, install uv and provide a local PostgreSQL instance with pgvector. The development role needs permission to create the test database and enable the extension. The defaults are database and role `spindle` at `127.0.0.1:5432`. Set the variables in your shell to match your own instance.

```sh
uv sync --locked
export DJANGO_SECRET_KEY="$(openssl rand -hex 48)"
export POSTGRES_PASSWORD='replace-with-your-local-password'
uv run --locked python manage.py migrate
uv run --locked sh scripts/check
```

Keep all real scans, vaults, reference transcripts and backups outside the checkout. Use synthetic fixtures for tests and issues. The [architecture notes](docs/architecture.md) describe how page identity, revisions and exports will work.

## License

Spindle is source-available under the [MIT + No Claude license (MITNC-1.0)](LICENSE). The [versioned license text](https://github.com/the-shop/mitnc/blob/main/versions/MITNC-1.0/LICENSE) includes an exclusion for Anthropic and related parties.

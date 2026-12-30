# Configuration and self-hosting boundary

## Development today

Run commands from the repository root. [Compose](../../compose.yaml) runs a
development server and a PostgreSQL 16 database with pgvector. It builds
from the [Dockerfile](../../Dockerfile), mounts `spindle/` for live edits and
stores PostgreSQL in the project-scoped `postgres` volume. There is no media
or vault mount. Keep even development credentials private.

[Initialization](../../scripts/init-env) uses OpenSSL to create an owner-only
`.env` if it is missing. It never replaces an existing file. The
[example](../../.env.example) lists names. Copying it verbatim would leave
required values empty. Compose interpolates the local environment and passes
specific values to the containers. Host Django reads only process variables.
An exported shell value can override `.env`.

| Variable | Compose | Host Django |
| --- | --- | --- |
| `DJANGO_SECRET_KEY` | Required, generated locally | Required |
| `POSTGRES_PASSWORD` | Required for both services, generated locally | Required for the configured role |
| `DJANGO_DEBUG` | Defaults to `1` for local development | Off unless exactly `1` |
| `SPINDLE_PORT` | Host port, default `8000` on `127.0.0.1` | Unused |
| `POSTGRES_HOST` | `db` | Defaults to `127.0.0.1` |
| `POSTGRES_PORT` | Service port `5432` | Defaults to `5432` |
| `POSTGRES_DB`, `POSTGRES_USER` | Both fixed to `spindle` | Each defaults to `spindle` |

Django [settings](../../spindle/settings.py) allow only localhost and loopback
hosts. The server listens on all interfaces **inside** its container. Only
the host loopback port is published. PostgreSQL has no published port.
Use an up-to-date engine. See Docker's
[port publishing caveat for versions before 28](https://docs.docker.com/engine/network/port-publishing/).

The database initializes its role on first creation of the volume. Keep
`.env` with that installation. Replacing a password string cannot rotate
an existing role. Changing the Compose project name selects a different
volume. Investigate apparent data loss before creating or deleting anything.
Use `docker compose config --quiet` to validate without printing credentials.

## Before any non-local use

**Future operating requirements.** The project includes no production
deployment configuration. Never point a public port at this stack. A phone
test route must be designed and documented for
[issue #1](https://github.com/aaronspindler/Spindle/issues/1). Turning debug
off alone is insufficient.

- Restrict access to the intended private network. Use an appropriate app
  server, authenticated access, HTTPS and explicit host, CSRF origin and
  proxy trust settings. Disable debug for any remote access. Set secure
  cookies, address forwarded headers and apply request limits.
- Provision a restricted database role and arrange extension installation
  and migrations deliberately. Separate static assets from private originals.
  Provide persistent storage, space alerts, secret rotation and tested backups.
- Review the [Django deployment checklist](https://docs.djangoproject.com/en/5.2/howto/deployment/checklist/),
  [privacy boundaries](../architecture/security-and-privacy.md) and
  [restore requirements](backup-and-restore.md). Run Django deployment
  checks against the eventual production settings. Never infer deployment
  readiness from the development health probe.

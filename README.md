# Spindle

*Write on paper. Follow the thread.*

[![Checks](https://github.com/aaronspindler/Spindle/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/aaronspindler/Spindle/actions/workflows/ci.yml)
[![Source available under MITNC-1.0](https://img.shields.io/badge/source--available-MITNC--1.0-542568)](LICENSE)

Spindle is a self-hosted companion for handwritten notebooks. You remember
a few words from a workshop idea, but which notebook was it in? The goal
is to find the page, open the original photograph and follow the idea into
other notebooks without changing how you write.

**Development status** — The Django development page, admin, PostgreSQL
with pgvector, health check and tests work today. The notebook features
below are planned. [Capture a page](https://github.com/aaronspindler/Spindle/issues/1)
is the first implementation task.

## What comes next

- **Digital notebooks.** Photograph a page on a phone, keep every original,
  enter or correct text beside it and find a phrase later. Export readable
  Markdown and linked photos to an optional Obsidian vault.
- **Discovery.** Search by meaning, compare related passages and review
  connections between people, projects and ideas across notebooks.
- **Integrations.** Explore more capture methods and scoped automation after
  the local workflow is dependable.

The archive should stand on its own. Keep approved writing separate from
machine drafts. Prefer local processing and require permission before sending
private material to a hosted model. See the [roadmap](docs/roadmap.md).

## Run the development stack

Use Git, Docker with Compose supporting `--wait`, Make and OpenSSL. You do
not need a model, API key or Obsidian installation.

```sh
git clone https://github.com/aaronspindler/Spindle.git
cd Spindle
make up
```

Open [Spindle](http://127.0.0.1:8000/) and look for “PostgreSQL and pgvector
are ready”. The [health endpoint](http://127.0.0.1:8000/health/) returns
200 when the database and extension are available, otherwise 503.

This is a loopback development server with debugging enabled by default.
Keep it local and use synthetic data. `make up` generates a missing private
`.env` and applies migrations. Keep the credentials with the database volume.

## Develop

Python 3.12, Django 5.2, PostgreSQL 16 and pgvector run in Compose.
uv locks dependencies. Ruff, mypy, Django's tests and GitHub Actions check
changes. Run `make check` for local validation, `make logs` to inspect services
and `make down` to stop them while keeping the database.

- [Setup, commands and host alternative](docs/development/getting-started.md)
- [Documentation index](docs/README.md) · [Architecture](docs/architecture.md) · [Design](DESIGN.md)
- [Contributing](CONTRIBUTING.md) · [Agent instructions](AGENTS.md) · [Security](SECURITY.md) · [Changelog](CHANGELOG.md)

## License

Spindle is source-available under [MIT + No Claude (MITNC-1.0)](LICENSE).
The [versioned license text](https://github.com/the-shop/mitnc/blob/main/versions/MITNC-1.0/LICENSE)
describes the exclusion of Anthropic and related parties.

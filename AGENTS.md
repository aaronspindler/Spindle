# Working on Spindle

- Read [the roadmap](docs/roadmap.md) for scope and [the architecture notes](docs/architecture.md) for data ownership.
- Use `make up` for local development and `make check` for validation. The README includes a host-based alternative. Use uv to update dependencies and commit the resulting lockfile.
- Keep real handwriting, photos, vault files, credentials and model responses out of the repository and CI logs. Use synthetic test data.
- Preserve original files and reviewed text. Cover repeat uploads, retries and conflicting edits when changing those paths.
- Keep tests independent of model providers, network access and a running Obsidian client.
- Update the roadmap and relevant documentation when behavior changes. Distinguish shipped features from proposed ones.

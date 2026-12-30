# ADR 0004 — Publish a readable copy to the vault

**Status** — Accepted direction for [manual export](https://github.com/aaronspindler/Spindle/issues/2).
The file layout is proposed.

## Context

A writer wants to search in Obsidian and follow a photograph link even with
Spindle offline. The writer may rename a file or add a personal link in the
vault. The archive must remain independently useful.

## Decision

Start with one UTF-8 Markdown file per physical page, stable ID in its name
and frontmatter, approved text in the body and a relative embed of a copied
original. Publish one way into an explicitly selected directory. Detect
external changes against the last export, stop for review and skip identical
files. Keep user content and generated links distinguishable.

## Alternatives considered

A service URL loses offline access. A required plugin ties the archive to
one editor. Treating the vault as a live database makes approval history,
concurrent edits and rollback depend on other applications.

## Consequences

The copy takes space and can disclose metadata outside Spindle's access
controls. It needs its own backup. Coordinating file and database state
requires recoverable publication and three-way comparison. See the
[export design](../architecture/obsidian-integration.md).

## Revisit when

Review real conflict frequency after a second notebook. Consider richer sync
only with explicit import approval, rename and deletion semantics, successful
interruption tests and a way to disable it without losing offline readability.

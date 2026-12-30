# ADR 0002 — Keep the paper trail

**Status** — Accepted for [capture](https://github.com/aaronspindler/Spindle/issues/1)
and subsequent review. No notebook schema exists yet.

## Context

A writer returns to page 7 after a week, adds a line and scans it again.
The first photo and corrected spelling are still valuable. Two ideas on
the page might eventually be organized separately.

## Decision

Give physical pages, scans and reviewed revisions independent identities.
Keep all accepted original bytes in private, durable local storage. Let
PostgreSQL own identity, ordering, access, review history and references.
Append approved corrections explicitly. Model a logical note later as ordered
passages across reviewed pages. Keep any permanent removal owner-authorized.

## Alternatives considered

A path as identity breaks on rename. One mutable file per page loses earlier
evidence. Storing only the latest generated text erases corrections. Keeping
all media inside PostgreSQL simplifies a single snapshot but increases
database transfer and recovery work for a photo-heavy archive.

## Consequences

A digest scoped to a page handles retries without conflating different pages.
Files and metadata need [coordinated recovery](../deployment/backup-and-restore.md)
and orphan handling. Every scan consumes storage. See the
[domain model](../architecture/domain-model.md) for authority and conflicts.

## Revisit when

Measure space, integrity and restore time on real installations. Evaluate
S3-compatible storage if the host filesystem limits capacity or recovery.
Changing the storage backend must preserve identities, digests and permissions.

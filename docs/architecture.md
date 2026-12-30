# How Spindle will handle a page

This is the design for [v0.1](roadmap.md). Only the Django service and PostgreSQL with pgvector are implemented.

## Identity and preservation

A notebook has a stable ID and a human-readable label. A page has its own ID, a notebook and a position. Renaming a notebook or changing a position keeps the page ID intact. Start with one Markdown file per physical page. Future logical notes can reference passages on several pages.

Each scan records the page ID, timestamp, byte digest and private original location. Preserve the original bytes. Use a separate derivative for display or recognition when conversion is necessary. A repeated upload of the same bytes for the same page is idempotent. Two different photographs of a page require explicit association with that page.

A transcription attempt belongs to one scan. Preserve its provider, model, prompt version, output and state. Approved revisions belong to the page. A delayed recognition result can only create a draft. User edits always require an explicit decision to replace.

## Ownership and recovery

| Record | Authoritative store | Recovery rule |
| --- | --- | --- |
| Original photographs | Private file storage | Back up every revision and verify byte digests on restore |
| Page IDs, scan history, approved revisions and export state | PostgreSQL | Back up with the original files |
| Obsidian edits and personal links | User vault | Preserve externally changed files until reviewed |
| Embeddings and suggestions | Derived database records | Rebuild from approved text and the recorded model version |

For the first release Spindle exports reviewed text to a dedicated directory in an existing vault. No plugin or running Obsidian process is needed to write these files. The user controls synchronization between devices.

Use a stable page ID in frontmatter and the filename. Keep the full approved transcription in the body alongside the notebook, page number and a relative image embed. Stage new files next to their destinations and publish the image before the Markdown. Record the last exported revision, path and digest. Compare before every update, skip identical output and preserve conflicting changes for review. If an ID is missing or ambiguous after a rename, stop the export for that page.

## Processing and discovery

Start with one Django codebase and service boundaries for capture, recognition, export and retrieval. Introduce a worker when recognition starts. Persist job state, retry transient failures and use a fake provider in automated tests. Never send a real page to a remote provider without explicit configuration.

Keyword search covers approved text first. Later, use PostgreSQL text ranking and pgvector similarity to retrieve passages from the same corpus. Track the embedding model and text revision so updates can invalidate stale results. Skip generated links when embedding.

Notebook order and approved entity matches can produce real Markdown links. Similarity suggests a relationship with a supporting passage. Keep weak matches out of the permanent graph. Preserve user links when regenerating Spindle's section. Revisit a dedicated graph service only if measured workloads justify it.

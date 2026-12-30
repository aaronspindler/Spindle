# Domain model and data ownership

**Accepted invariants, proposed records.** Django's existing user is the only
entity below available today. [ADR 2](../decisions/0002-archive.md) fixes the
preservation rules. Decide field names, keys and indexes in the issue that
first needs them.

A notebook is a physical volume. Page 7 is one side of a leaf. A photo taken
on Monday and one taken after adding a line on Tuesday are two scans of that
page. A shopping list and a sketch on Monday's page might become separate
logical notes. The sketch might continue onto page 8. Neither splitting notes
nor adding a scan renumbers a page.

## Relationships

This diagram shows the proposed archive. Optional relations permit manual
entry with no model. A page owns the review history even when the draft
comes from a particular scan.

```mermaid
erDiagram
    User ||--o{ Notebook : owns
    Notebook ||--o{ Page : orders
    Page ||--o{ Scan : preserves
    Scan ||--o{ Transcription : sources
    Page ||--o{ TranscriptionRevision : records
    Scan ||--o{ TranscriptionRevision : illustrates
    Transcription o|--o{ TranscriptionRevision : informs
    TranscriptionRevision ||--o{ Passage : locates
    Passage }|--o{ Note : forms
    Passage ||--o{ NoteChunk : anchors
    NoteChunk ||--o{ Embedding : encodes
    User ||--o{ Integration : configures
    Integration ||--o{ Export : receives
    TranscriptionRevision ||--o{ Export : supplies
    Entity ||--o{ EntityAlias : has
    Note }o--o{ Entity : mentions
    Note }o--o{ Tag : carries
    Note ||--o{ Attachment : includes
    Note ||--o{ Relationship : originates
    Note ||--o{ Relationship : targets
```

### Archive and review

- **User** is the owner. Use `settings.AUTH_USER_MODEL` in relations. Begin with
  one operator and one owner. Scope every query, constraint, file, task and
  export through that owner. A second account is a test for isolation. Sharing
  would require an explicit access model and revocation rules.
- **Notebook** has a mutable label. **Page** has an ordered position unique in
  that notebook. Give both opaque public UUIDs. Use server-generated scan UUIDs
  independent of the page, byte digest and storage path. Never recycle
  identifiers. Renaming or inserting page 2 between 1 and 3 preserves all IDs.
- **Scan** identifies an immutable private object, page, SHA-256 digest, byte
  count, verified type, dimensions and receipt time. A display rotation is a
  derivative. Keep multiple distinct captures and let the owner choose which
  one to review. The newest image need not be the source of approved text.
- **Transcription** records one attempt on one scan, including state, model
  provenance, draft and uncertainty. Retain runs separately. A failed or late
  run cannot change approval.
- **TranscriptionRevision** records a human save against a page and reference
  scan, optional starting attempt, predecessor, author, time and exact text.
  A manual first revision has no attempt. A correction appends a revision.
  Approval advances a single current reference atomically against the expected
  base. Confirm that all sources belong to that page. Keep stale submissions
  available for comparison. Restoring older wording creates a new revision.

### Later discovery and integration records

- A **Note** has a stable identity and ordered **Passage** references. Each
  passage pins a reviewed revision and a half-open range of Unicode code points
  in its stored text. Many passages can cite one revision. A correction flags
  references for re-anchoring. Never silently point an old offset at new words.
- **NoteChunk** is a bounded retrieval unit with a passage, source revision,
  offsets, digest and splitter version. Start v0.2 with passages of a reviewed
  page even if no logical notes exist. **Embedding** keys a vector to its
  chunk and model space.
  Keep one result per compatible input and configuration.
- **Entity** is a reviewed subject. **EntityAlias** records a spelling with
  context. A mention cites the passage that supports it. **Tag** is an owner's
  reusable classification. Keep suggested tags separate until accepted.
  **Relationship** records typed endpoints, direction and decision, with
  distinct supporting evidence. The diagram shows note links. Entity mentions
  can also connect notes through an entity. See [retrieval](search-and-retrieval.md).
- **Attachment** is an additional source file with its own digest and owner.
  A later PDF import would retain one source PDF and trace each rendered
  image to its sheet. Never let an attachment replace a scan.
- **ProcessingJob** tracks one operation and its concrete source version,
  lease, attempts, result and safe failure state. It can reference different
  inputs by operation, so the diagram omits it. Use explicit references as
  each [stage](processing-pipeline.md) is introduced.
- **Integration** defines an owner's destination, permissions and credential
  reference. **Export** tracks a publication for that destination and page,
  including revision, scan, generator inputs, last bytes, paths and digests.
  Keep a single current baseline per destination and page.

## What to preserve

| Authority | Recovery contract |
| --- | --- |
| Private storage | Original photos and source attachments retain their exact bytes indefinitely. Verify digests against PostgreSQL. |
| PostgreSQL | Restore identities, order, permissions, file references, drafts and their provenance, revisions, approvals, human links, decisions, jobs and export baselines. A rerun cannot reproduce a historical model decision. |
| User's vault | Preserve external wording, filenames, links, attachments and edits. Resolve divergence through [conflict review](obsidian-integration.md). Export does not transfer authority over reviewed text. |
| Derived data | Rebuild previews, chunks, indexes, vectors and unreviewed suggestions from versioned inputs. Keep generated interpretation separate from source text. Preserve any annotation the writer has adopted. |

## Retry, removal and recovery

1. Stream bounded data to private staging and validate it. Scope an upload
   request ID to owner and intent. Reject reuse with different input.
   Bind rescans and confirmations to the stable page UUID and expected state.
   Recheck ownership and state before writing. If numbering changed, return a
   completed replay by its original ID or require reconfirmation. Never
   redirect a pending upload to the new occupant of a position. Use
   database uniqueness on notebook and position, then page and digest, to
   settle races. A repeat returns the existing scan. The same photo on a
   different page conveys no identity or information about other owners.
2. Ask before attaching a distinct photo to an occupied page. Publish under a
   new storage key without replacing an object. Verify durable bytes before
   acknowledging a committed scan. Keep database transactions short. If a
   write fails, expose no successful scan. If the commit fails, reconcile or
   quarantine the unreferenced object privately. An uncertain write is never
   a reason to delete an original.
3. Prefer reversible archival. Exclude archived sources from retrieval,
   exports and queued work, retain history and recheck ownership on restore.
   Flag broken references. Never cascade a notebook operation into deleting
   originals or vault files.
4. Permanent removal requires explicit authorization for the identified data
   and a recovery plan. Explain derivative, backup and external-copy retention
   first. Record a minimal outcome, invalidate dependent work and verify the
   result. Retention periods and purge tooling remain open. Restore from a
   [coordinated backup](../deployment/backup-and-restore.md) after actual loss.

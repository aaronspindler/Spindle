# From capture to reviewed text

**Proposed workflow.** The current stack has no ingestion service, worker or model.
The [first two issues](../plans/first-vertical-slice.md) can deliver a usable
archive with ordinary Django requests and manual entry. Add background execution
for [#4](https://github.com/aaronspindler/Spindle/issues/4).
Keep one codebase. Each stage owns its output and can fail without undoing earlier work.

## What must finish before the next step?

| Stage | Input, output and recovery |
| --- | --- |
| 1. Ingest | Authorize the notebook and page. Stream into bounded private staging under a server-generated name, computing the SHA-256 digest. |
| 2. Validate | Check actual format, size, dimensions and bounded decoding before accepting a scan. Resolve repeat uploads within the same owner and page. Ask before attaching a different photo. |
| 3. Record metadata | Keep the original unchanged. Record digest, byte count, detected format, dimensions, orientation and receipt time. Treat camera dates as hints. Exclude location from extracted metadata by default. |
| 4. Prepare an image | Rotate, deskew or resize a **copy** only when needed. Record the transform version and input digest. Keep margins visible and offer the original if preprocessing fails. |
| 5. Transcribe | An optional [provider](ai-providers.md) produces a scan-specific `Transcription` draft with uncertainty markers. Manual entry works before, during and after inference. |
| 6. Review | Compare with the photo. Explicit approval appends a page-scoped `TranscriptionRevision` and moves the current pointer only if its base still matches. If another tab saved first, keep both edits available for comparison. |
| 7. Segment | Later, propose ordered passages across approved revisions. Record source offsets. Let the owner split or join logical notes without changing page order or text. |
| 8. Extract entities | Later, identify typed mentions with supporting spans. Defer ambiguous names to review. |
| 9. Embed | Later, encode approved passages with a compatible embedding model. Keep the source revision and chunking version. |
| 10. Discover relationships | Later, combine evidence for review while retaining its [distinct origins](search-and-retrieval.md). A suggestion cannot approve itself. |
| 11. Search | v0.1 reads the current approved page directly. Later, build text and vector indexes independently. Search must still work during a model outage. |
| 12. Export | On request, publish the [reviewed page and image](obsidian-integration.md). Stop on an external edit. A vault failure must leave the archive readable. |

Stages 11 and 12 can start immediately after 6. Neither waits for segmentation,
entity extraction or embeddings. A rescan starts a new scan history entry on the same
page. Show any previous corrections during review, even if the new draft arrives late.

A database rollback cannot undo a file write. Verify durable private storage before
acknowledging capture. On an interrupted write, reconcile staged files and committed
references by digest before retrying. Quarantine unclaimed originals for recovery.
See [data ownership](domain-model.md) for the preservation rules.

## Job lifecycle

A `ProcessingJob` represents one requested operation. **Completed** for recognition
means a draft is available. Human review and export are separate decisions.

```mermaid
flowchart LR
    Q[Queued] -->|Claim| R[Running]
    R -->|Result saved| C[Completed]
    R -->|Safe transient failure| W[Retry scheduled]
    W -->|Due| Q
    R -->|Permanent or exhausted| F[Failed]
    F -->|Owner authorizes retry| Q
```

- **Enqueue once.** Store the job with the triggering change in a short database
  transaction. Use a unique key over owner, operation, source ID and version, effective
  configuration and explicit run ID. A replay reuses that ID. A deliberate new run
  gets a new one. Include the integration and export inputs for file operations.
  [After-commit notifications](https://docs.djangoproject.com/en/5.2/topics/db/transactions/)
  can wake a worker. A pending-job scan recovers a missed notification.
- **Claim briefly.** Start with one worker. If workers compete, claim a due row with
  [row locking](https://docs.djangoproject.com/en/5.2/ref/models/querysets/#select-for-update)
  and skip locked jobs. Commit a time-limited lease and attempt number, then perform
  external work outside the transaction. Bound concurrency per provider. Renew slow
  jobs within a deadline. On lease expiry, reconcile any external side effects
  before requeuing the job.
- **Publish conditionally.** Recheck ownership, authorization and the active lease
  before saving a result. Commit database output and completion together. A
  superseded worker cannot publish. Keep attempts tied to their actual scan.
  Discard obsolete index output if the approved revision changed. Serialize vault
  writes per destination and recheck the files on disk even after a retry.
- **Retry selectively.** For safe transient failures, allow three attempts in total
  before manual intervention. Use exponential backoff and jitter. Respect provider
  retry delays. Reconcile uncertain side effects first, including a lost response
  to a paid request. Reuse a provider idempotency key where supported. If the
  outcome is uncertain, require an explicit decision before resubmitting. Invalid
  input, denied access and conflicts need action. Show a safe reason and preserve
  the last successful result.

Exercise a crash between enqueue and notification, a worker dying mid-call, duplicate
delivery, a correction during inference and an export interrupted after image creation.
Verify recovery across restart using synthetic data, a controllable clock and a fake
provider. Choose the task runner at #4 based on persistence, retry and maintenance
costs. No broker is required for capture.

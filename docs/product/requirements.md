# From paper to a personal library

*Write on paper. Follow the thread.*

Someone closes a notebook halfway through a page. Three weeks later they
remember the phrase “copper lantern” but have forgotten which notebook they
used. They should be able to find the page, see the original ink and add a
photo of the finished page without losing the first version.

These are **planned journeys**. The [roadmap](../roadmap.md) sets release
boundaries. The [development stack](../../README.md) currently has no notebook
workflow.

## What the writer can count on

- Capture should end as soon as the writer knows the photograph is safe. Allow
  typing, recognition, review and export to happen later. A failed model or a
  disconnected vault must leave the page readable in Spindle.
- A **notebook** represents a physical volume. A **page** is one side of a
  leaf, with a position in the volume. A **scan** is a particular photograph
  of that page. The writer can change the label or order without losing identity.
- A **draft** is proposed text. A **reviewed revision** records what the writer
  accepted. A future **note** represents an idea. One page might contain three
  notes and one note might continue onto the next page. The first export uses
  one Markdown file per page, even in those cases.
- The owner decides which pages leave the installation. A **vault** is a
  user-controlled folder of notes and attachments. Export is optional.
  A vault alone cannot restore revision history.

## Digital notebook MVP

The first two issues cover the shortest useful path through journeys 1–3
and 7. The remaining v0.1 work adds draft review, literal search, reconciliation
and recovery. Each journey below includes a way to check the outcome.

1. **Create a notebook.** Sign in, give a volume a label and return to it from
   the library. Select an existing page number or enter a new one. A blank
   label should invite correction. Similar labels must never silently merge
   two volumes or expose another owner's notebook.
2. **Capture one page.** On a phone, confirm notebook and page, take a picture
   or pick an existing JPEG or PNG, then save. Reopen the exact original after
   a restart. A cancelled camera, unsupported HEIC file, excessive image size
   or interrupted write leaves a clear way to try again. Replay after a lost
   response produces one scan. A different image requires confirmation.
3. **Review beside the photograph.** Type from the scan or inspect a draft
   with uncertain passages marked. Keep the same place when switching between
   text and image on a narrow screen. Compare paragraphs and checkboxes with
   the image before approving. A failed recognition attempt still allows entry
   by hand. Model commentary stays outside the transcript.
4. **Correct a word.** Change “copper lantern” to “copper lathe” and approve.
   The new revision becomes current and the old one stays recoverable. A stale
   browser tab must flag a conflict. A late draft cannot undo the correction.
5. **Finish a page later.** Choose the existing page, add the photograph with
   an extra line and review what changed. Both photographs and their drafts
   remain available. Keep earlier corrections until the writer approves a
   change. Uploading the second photograph again leaves two scans in total.
6. **Find an exact phrase.** Search Spindle for “copper lathe” after the
   correction. Show the page once even if the phrase repeats. Open the source
   image. The old phrase should disappear if it occurs only in draft or
   superseded text. An empty query should invite a search term.
7. **Read in Obsidian.** Choose a private export destination. Export a reviewed
   page with Obsidian closed, then search its body and follow the relative
   image embed with Spindle stopped. Repeat unchanged and verify neither file
   is rewritten. Once neighboring pages exist, follow previous and next links
   in paper order. A missing vault must leave the reviewed page intact.
8. **Resolve a vault conflict.** Edit a name and add a link in Markdown, rename
   the file, then approve an extra line in Spindle. Compare the previous export,
   current file and new text before deciding what to keep. Cancelling leaves
   both sides untouched. Missing or duplicated page IDs require review.
9. **Back up and restore the archive.** Pause writes and take a consistent
   private backup of the database, all originals, vault and required
   configuration. Recover it into an isolated installation. Reopen both scans,
   the corrected text and a vault-only link, then compare file hashes. A
   missing image or hash mismatch prevents declaring recovery successful.

## Discovery after the MVP

10. **Recall an idea in different words (v0.2).** Search for “keeping a shed
    dry” and find a passage about workshop humidity across notebooks. Show the
    supporting words and route back to the page. If embeddings are unavailable,
    keep keyword results usable and disclose the limitation.
11. **Discover related notes (v0.2).** From a passage, inspect suggestions
    with their notebook, page and evidence. Omit the source page from results.
    A weak or empty match set should leave the reader free to continue reading.
12. **Review a suggested link (v0.2–v0.3).** Inspect why two passages match.
    Accept once to retain a link or reject to leave the vault unchanged.
    Regenerating the same evidence must respect that decision. A shared name
    alone cannot establish that two people are the same.
13. **Browse connections (v0.3).** Start at a reviewed topic, filter by
    relationship type and follow an edge to its evidence and original page.
    Provide the same path as a keyboard-accessible list. An isolated topic
    should explain why no connections appear. Hide inaccessible notes and edges.

## Additional capture methods

These are proposals without a release commitment. A single image picked on
the phone is already in journey 2.

14. **Register a physical volume by QR code.** Pair a label with a chosen
    notebook, then scan it while signed in to confirm the destination. A code
    conveys no reading rights. Offer manual selection when the label is damaged,
    unknown, revoked or already associated with a different notebook.
15. **Capture several pages.** Photograph a sequence, inspect thumbnails,
    reorder or retake a frame and confirm the page numbers before saving.
    Show each outcome. If the middle upload fails, retry only that page and
    preserve the order and successful uploads.
16. **Import photographs or scanned PDFs.** Preview file and sheet order,
    choose destinations and retain each original including the source PDF.
    Trace each rendered page to its sheet. Flag duplicates, ambiguous spread
    boundaries, encrypted documents and excessive page counts before accepting
    the affected files. Allow correction without reimporting successful items.

See the [domain model](../architecture/domain-model.md) for record ownership,
the [interaction specification](../../DESIGN.md) for accessible layouts and the
[first slice](../plans/first-vertical-slice.md) for the initial implementation.

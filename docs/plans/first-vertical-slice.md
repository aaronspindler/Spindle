# Photograph a page and find it in Obsidian

**Proposed for v0.1.** This is a plan for two separately reviewable changes.
Start with [#1, capture](https://github.com/aaronspindler/Spindle/issues/1).
Only after its checks pass, take on
[#2, manual review and export](https://github.com/aaronspindler/Spindle/issues/2).
The handwriting pilot can proceed independently. Neither change needs a
recognition provider, a worker, a graph or a plugin.

## One example throughout

Use a synthetic photograph of a fictional notebook named *Workshop*, page 7.
Record the input SHA-256 digest. Include two paragraphs and a checkbox with
the distinctive phrase “copper lantern”. The owner should be able to photograph
the page, leave, return to type the text, approve it and export. With Spindle
stopped, the writer should find the phrase in a disposable Obsidian vault and
open a photograph whose bytes match the input.

Generate test images locally and keep the vault in an isolated temporary
directory. Use a second test user for access checks. Never point tests at
a personal vault.

## Change 1 — private capture

Read the [domain model](../architecture/domain-model.md),
[privacy boundaries](../architecture/security-and-privacy.md) and
[design specification](../../DESIGN.md). The starting scaffold has Django
authentication, an admin site and a database health check. It has no
notebook storage or signed-in capture flow.

1. **Decide the write boundary.** Choose and document upload byte, dimension
   and pixel limits, supported decoding and a private persistent local
   volume outside the web root and checkout. Keep Compose's web listener on
   loopback. Test that originals survive container recreation.
   Explain how to back up the new storage together with PostgreSQL.
2. **Represent only capture.** Add a Django app and migration for notebooks,
   pages and scans. Give notebooks an owner and label. Enforce uniqueness of
   a page position within its notebook and of a SHA-256 digest within its
   page. Use separate opaque UUIDs for pages and scans, independent of names,
   positions and paths. Verify a second owner cannot select, modify or read
   the first owner's data.
3. **Validate the file.** Evaluate Pillow for bounded JPEG and PNG decoding
   at #1. Defer OpenCV until a measured preprocessing need justifies it.
   Start with generated JPEG and PNG fixtures. Bound
   upload size during ingestion and check the decoded type and dimensions.
   Reject corrupt, oversized, misleading or unsupported input with a useful
   recovery path. Document iPhone HEIC handling and how to provide JPEG or PNG
   when conversion is unavailable. Any conversion or rotation produces a
   separate derivative. Preserve every accepted original byte.
4. **Make retries safe.** Retain the same request ID on replay. Stage privately
   under a server-generated name. Recheck ownership during the write. Bind
   an existing page and any confirmation to its UUID and expected state.
   Test renumbering between selection and save. Reconfirm changed targets
   instead of writing to another page at the old position. Resolve
   the page and enforce uniqueness in PostgreSQL during concurrent retries.
   Return the existing scan for identical bytes. Ask before linking a
   distinct image to the same page. Store it as a new scan. Never
   overwrite a file.
5. **Handle partial writes.** Publish the complete original before marking the
   scan saved. A database transaction alone cannot roll back a filesystem
   write. Inject storage failure and a crash before database commit. Report
   failure without claiming success or exposing a broken scan. Reconcile
   unreferenced files privately on retry. Keep uncertain originals for review
   without an automatic purge.
6. **Finish the phone path.** Use a signed-in, CSRF-protected Django form.
   Let the owner create or choose a notebook, enter or choose a page number,
   take or pick one image and confirm. Make retry and successful retrieval
   clear without requiring text entry. Check owner access on every original
   read, including direct requests. Exercise the flow with a keyboard and on
   a narrow screen.

**Stop after #1.** Run the Django tests and `make check`. Check anonymous
and cross-owner denial, malformed files, failed writes and duplicate retries.
Demonstrate one page and one byte-identical scan after a restart, then show
that a different image requires explicit association. Document a private
phone test route with HTTPS, restricted hosts and debug off for any remote
access. Keep the default development listener local. Record which device
checks were actually performed. No vault should be needed to pass #1.

## Change 2 — manual review and portable export

1. **Enter and review.** Show the photograph and editable text together.
   Preserve paragraphs and checkbox syntax. Save a page-scoped reviewed
   revision referencing its scan. Preserve both versions for review if the
   starting revision changed while editing. Verify an unauthorized reader
   cannot view or export a revision.
2. **Prepare the destination.** Follow the
   [Markdown contract](../architecture/obsidian-integration.md). Make the
   private vault subdirectory optional and explicit. Constrain every write
   to that root. Test traversal, symlinks, collisions, missing mounts and
   unwritable directories. A destination error must leave the revision safe.
3. **Render reproducibly.** Name the UTF-8 Markdown file by stable page ID.
   Put the ID, notebook and page number in frontmatter. Keep the complete
   reviewed text in the body, add a relative image embed referring to a copy
   of the scan and mark any generated section explicitly.
   Test punctuation and line breaks without requiring Obsidian.
4. **Publish carefully.** Compare the previous export record with the current
   files. Preserve both versions and stop on unexpected changes or mismatched
   IDs. Skip identical output. Stage beside each target, publish the image
   before the Markdown and record the last exported Markdown bytes, file
   digests, paths and exported revision. Preserve enough state to recognize
   an interrupted publication. Retry must not overwrite an unrelated file.
   Defer rename reconciliation and three-way review to #5.
5. **Prove portability.** With Obsidian closed, export to the disposable
   vault. Repeat unchanged and compare hashes and modification times of both
   files. Interrupt between publications and before recording success. Retry
   safely. Edit the Markdown externally and verify a further export stops
   without losing that edit. Repeat with an altered image.

**Stop after #2.** Run automated checks without Obsidian, including resolving
the relative image path and comparing original bytes. Separately verify the
example by opening an intact disposable export with Spindle offline, searching
for the phrase in Obsidian and following the embed. Record missing manual
evidence explicitly. The full [release check](../roadmap.md) comes later.

## Recovery during either change

On a failed rollout, stop new writes, keep the database, private files and
vault together and identify the last verified revision or export. Resume
only after comparing IDs and digests. Test restoration in isolation before
switching versions. Never reverse a migration that drops captured data or
discard a conflicting file as a shortcut to a green check.

## Codex prompt for issue 1

```text
Implement only https://github.com/aaronspindler/Spindle/issues/1 on a dedicated
branch from the current foundation. Read the live issue and its acceptance
checks, AGENTS.md, DESIGN.md, docs/roadmap.md and Change 1 in
docs/plans/first-vertical-slice.md. Inspect current code and preserve unrelated
work. Use a Django form. Let a signed-in phone user create or choose a
notebook, select or enter a page number, take or pick a photo and reopen it
after restart. Put “Save original” within thumb reach. Keep the notebook and
page selected after cancellation or failure. Reconfirm a changed destination.
Show success only after both the original and the scan record are stored.

Give pages and scans separate stable IDs. Validate JPEG/PNG type, dimensions
and size. Keep exact bytes in private persistent local storage outside the
web root using server-generated paths. Check owner access on every operation.
A replay must leave one page and one scan. Ask before attaching a different
image as another scan.

Document iPhone HEIC fallback and a private phone testing route. Keep
development on loopback and debug off for any remote access. Use synthetic
images to test denial, invalid input, failed writes, retries and a restart
with byte comparison. Update relevant docs, run focused tests and make check,
then report evidence against each issue check and anything unverified.
Defer transcription, export, AI models and other issues. Do not deploy or publish.
```

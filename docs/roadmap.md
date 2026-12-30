# Spindle roadmap

*Write on paper. Follow the thread.*

The [development stack](../README.md) is ready. The first working version should let one person photograph a notebook page, type a line from it, find that line in Obsidian and open the original photo from the note. This path can work before we choose a handwriting model.

## v0.1 — One notebook, one local vault

Start with capture and manual export. Run the recognition pilot in parallel. Add review and rescan handling once those paths work. The [architecture notes](architecture.md) describe the storage and recovery rules.

- [ ] **[Save a page from a phone](https://github.com/aaronspindler/Spindle/issues/1)** — Start Django and PostgreSQL with pgvector using Docker Compose. Upload a photo through a signed-in browser and assign a notebook, page number and stable page ID. Retry the upload and restart the stack. Verify there is one page and its original bytes are unchanged.

- [ ] **[Complete the first export by hand](https://github.com/aaronspindler/Spindle/issues/2)** — Enter a transcript beside the photo. Export one Markdown file named by page ID and a linked copy of the image into a mounted vault. Search for a distinctive phrase in Obsidian and open the photo. Export again and verify that no files change.

- [ ] **[Run a 20-page handwriting pilot](https://github.com/aaronspindler/Spindle/issues/3)** — Start this alongside the manual export. Freeze a private set of 20 phone photos covering clear writing, cursive, crossed-out text and uneven lighting. Create checked reference transcripts and time manual entry. Give each candidate the same images. Record model version, settings, hardware, character error rate, missed lines, inference time and correction time per page. Keep the photos and transcripts out of Git.

  Choose a default only if median total time through correction beats median manual entry time and review catches every missed line on the pilot. If no model qualifies, keep manual entry as the default and document where recognition failed.

- [ ] **[Review machine drafts](https://github.com/aaronspindler/Spindle/issues/4)** — Store each recognition run separately from the approved text. Simulate a failed run, retry it and correct a word. Verify that rerunning recognition leaves the correction intact and that the exported note contains the approved word.

- [ ] **[Handle rescans and vault edits](https://github.com/aaronspindler/Spindle/issues/5)** — Attach a rescan to the existing page ID and retain both photos. Compare the vault file with the last export before writing. If it changed, show both versions and wait for a decision. Test a simultaneous correction and vault edit. Both must remain recoverable.

- [ ] **[Link neighboring pages automatically](https://github.com/aaronspindler/Spindle/issues/6)** — Generate previous and next links from explicit notebook order. Import pages 1 and 3, then insert page 2. Verify both directions in Obsidian and check that a repeat export adds no duplicate links.

## v0.1 release check

From a clean install, process all 20 pilot pages using the chosen workflow. Find a preselected phrase from each approved transcript in Obsidian, open all 20 originals and follow the notebook in order. Restore a backup into a fresh stack and reproduce the same Markdown and image files. Ship v0.1 when these checks and the conflict tests pass.

## v0.2 — Search across notebooks

- [ ] **Find a page in Spindle** — Search approved text using PostgreSQL full-text search and exact matching for names and numbers. Filter by notebook, date and page. Confirm a correction replaces the stale result.

- [ ] **Test related-page suggestions** — Index embeddings of approved passages in pgvector. Compare the top five matches against keyword search on hand-labeled examples. Show a matching passage for each suggestion. Test five known related pairs that use different wording. Aim to retrieve four partners in the top five results. Only accepted suggestions become permanent links. Verify that rejecting one leaves the vault unchanged.

## v0.3 — Connect recurring ideas

- [ ] **Link known topics** — Resolve unambiguous names against a reviewed topic and alias list. Offer ambiguous matches for review. Verify that approved links appear in the Obsidian graph and that manual links survive re-export.

Defer native mobile apps, two-way sync, shared notebooks and an Obsidian plugin until the file-based workflow has been used on a second notebook.

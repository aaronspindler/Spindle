# Portable Markdown and Obsidian

**Accepted direction, proposed file format.** No exporter, vault setting or
vault mount exists yet. [Issue #2](https://github.com/aaronspindler/Spindle/issues/2)
starts with one-way publication to a dedicated directory inside a local vault.
Spindle must work without a vault. The exported files must work without Spindle,
a plugin or a running Obsidian process.

## One page, one file

Proposed layout relative to a directory chosen by the owner. Names are
synthetic. Each original has its own scan ID.

```text
Spindle/
  pages/
    page-87f2db37-b18a-4c1c-858c-87763c10db56.md
  attachments/
    87f2db37-b18a-4c1c-858c-87763c10db56/
      13c584a6-1528-4605-9d27-f7a499d64297.jpg
```

Example of the proposed UTF-8 file, with a final newline and LF line endings.

```markdown
---
spindle_page_id: "87f2db37-b18a-4c1c-858c-87763c10db56"
spindle_scan_id: "13c584a6-1528-4605-9d27-f7a499d64297"
notebook: "Workshop"
page: 7
tags: [workshop]
---

# Workshop · Page 7

Find the copper lantern.

- [ ] Check the handle

![Original of page 7](../attachments/87f2db37-b18a-4c1c-858c-87763c10db56/13c584a6-1528-4605-9d27-f7a499d64297.jpg)
```

- Use a safe serializer for [YAML properties](https://help.obsidian.md/properties).
  Quote IDs and labels. Require one valid page ID. Bound input when reading
  changed files and reject duplicate keys. Emit only reviewed tags when available.
- Keep the full reviewed wording in the searchable body. Preserve paragraphs,
  lists and checkboxes. Render literal content safely. Text resembling HTML,
  remote embeds, frontmatter or generated markers must never become active
  instructions or a writable region. Preserve the exact source in PostgreSQL.
- Use lowercase UUID filenames and an extension from the verified format.
  Never derive storage paths from notebook labels or upload names. Use relative
  [Markdown links](https://help.obsidian.md/links) and [image embeds](https://help.obsidian.md/embeds).
  Encode path segments and spaces. Keep the chosen original byte-for-byte,
  including any embedded metadata. Explain this privacy cost before exporting.
  If a preview is needed, link the original separately.
- Preserve user-authored tags and links, including `[[Workshop ideas]]`.
  A link becomes an explicit graph edge only on approval. In
  [#6](https://github.com/aaronspindler/Spindle/issues/6), generate previous
  and next links in a delimited block between `<!-- spindle:links:start -->`
  and `<!-- spindle:links:end -->`. Order by paper position. Link only to
  approved pages the owner has published to this destination. Resolve each
  target's current relative path from its export record. Never disclose
  labels or IDs of unexported pages or publish them as a side effect.
  Update affected neighbors on insertion or rename. The same rules apply
  to later approved discovery links. Missing, nested or repeated expected
  markers require review.

## Safe publication

1. **Establish intent.** Require a verified, writable destination for this
   owner. Fail closed on a missing mount, unexpected directory, absolute or
   escaping path, symlink traversal, case-folding collision or ambiguous ID.
   Use root-relative, no-follow operations including for staging and final
   publication. A string prefix check cannot contain a write.
2. **Prepare deterministic bytes.** Record a pending operation with revision,
   source scan, output paths, format version, link inputs and expected hashes.
   Serialize writers per destination. Start updates from the last accepted file,
   carrying forward personal text, links, tags and unknown properties byte for
   byte. Track the previous generated portions separately from that merged file.
   Patch only known regions whose expected contents still match. If personal
   edits overlap a changed region or boundaries are ambiguous, require review.
   Never use the current time in rendered output. Compare actual files to both
   the last committed baseline and intended output. An identical known
   result changes no bytes or modification times.
   An unknown pre-existing file is a collision even if its name looks right.
3. **Publish or stop.** Stage complete files beside their destinations.
   Verify and flush before publication. Publish the image first without
   replacement. Recheck identity and prior bytes before publishing Markdown.
   Prefer exclusive creation. For replacement preserve the displaced version
   and verify it against the expected base before finalizing. A prior check
   followed by a blind rename can lose an editor's concurrent save. Where the
   filesystem cannot ensure recovery, leave a separate proposal for review.
4. **Reconcile.** Save the exact exported Markdown, paths, hashes, revision,
   scan and format inputs in PostgreSQL after verifying both files. After an
   interruption, recognize a pending operation's matching image and finish
   the missing note, or verify the complete pair and finish recording success.
   Preserve mismatches for review. A database transaction cannot make two file
   writes atomic. No retry may erase a user's edit or a previous original.

## When files change outside Spindle

For #2, pause automatically on divergence, unexpected disappearance, a changed
image or an ID mismatch. Show what happened and keep both copies accessible.
[#5](https://github.com/aaronspindler/Spindle/issues/5) adds reconciliation.

- On rename, look for the stable frontmatter ID within the configured root.
  Compare normalized Unicode names under the destination's case rules.
  With a unique validated match, keep the user's name and update the mapping
  after review. Recompute relative links if the directory changed. Zero or
  multiple matches require intervention. Never create a second page to compensate.
- Compare **last exported bytes**, **current vault bytes** and **new candidate**
  based on the approved revision. Highlight manual text, links and tags.
  Offer to keep the vault file, save a separate proposal, or explicitly approve
  a merged version. Recheck the files and revision before committing the choice.
  Cancelling retains all versions. Editing a file cannot approve a transcript.
- Two-way synchronization remains future work. It needs a reviewed import path,
  deletion policy, feedback-loop prevention and evidence from a second notebook.
  Vault sync between devices belongs to the user.

Exercise the [slice tests](../plans/first-vertical-slice.md) in a temporary vault,
then test the edited name, extra line, renamed file and repeated upload together.
After accepting a personal link in a merge, insert page 2, correct another
word and publish again. Verify that the link survives, a renamed target
resolves and an excluded neighbor stays private. A reader should find the
phrase and open the image offline.

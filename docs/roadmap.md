# Spindle roadmap

**Next up** is [#1, capture a page](https://github.com/aaronspindler/Spindle/issues/1).
The [first vertical slice](plans/first-vertical-slice.md) ends with #2. It
lets a writer type a line by hand, find it in Obsidian and reopen the photo
before choosing a model. The [product journeys](product/requirements.md)
describe the experience and edge cases.

The six linked issues define v0.1. Keep their acceptance checks when breaking
work into changes. Later milestones are proposals, with no promised dates.

## Foundation

**Goal.** A contributor can reproduce the development environment and follow
the same privacy, design and engineering rules as the next contributor.

**Scope.** Build on the [Django and PostgreSQL scaffold](../README.md),
pgvector migration, uv lockfile and Compose stack. Supply development commands,
CI, [architecture decisions](decisions/README.md), guidance and a design
reference. Exclude notebook features, model installs and production rollout.

**Exit checks.** From a clean checkout verify startup, database readiness,
the vector operation and failure responses. Run `make check`, validate links
and inspect the design preview at phone and desktop widths. Confirm developer
instructions lead to the same checks as CI. Document any unverified steps.
The main risks are leaking local data and instructions drifting from the build.

## v0.1 — Digital notebooks

**Goal.** One writer can preserve a physical notebook and retrieve a reviewed
page in Spindle or in one local vault. Start with the foundation and use a
disposable vault for development.

| Issue | Requires | Evidence before moving on |
| --- | --- | --- |
| [#1 Capture](https://github.com/aaronspindler/Spindle/issues/1) | Foundation | A signed-in phone saves a page. Replaying the upload and restarting leaves one page, one scan and identical private bytes. |
| [#2 Manual export](https://github.com/aaronspindler/Spindle/issues/2) | #1 | Review text, export to Markdown with the linked photo and find the phrase in Obsidian. Identical exports preserve hashes and modification times. Interruptions and collisions preserve prior files. |
| [#3 Handwriting pilot](https://github.com/aaronspindler/Spindle/issues/3) | Can run alongside #1 and #2 | Compare candidates on the same 20 private pages and ten lookups. Adopt a default only if median time through correction beats median manual entry and review catches every missed line. Otherwise keep manual entry as default and report aggregate failure cases. |
| [#4 Draft review](https://github.com/aaronspindler/Spindle/issues/4) | #2 and #3 | Process outside the request, show job state and uncertainty, and keep provenance per attempt. Simulate outages, retries and late results. An approved correction survives, exports and matches literal search once per page. |
| [#5 Reconciliation](https://github.com/aaronspindler/Spindle/issues/5) | #4 | Combine an edited name, a new line, a renamed note and a duplicate upload. Compare last export, vault and approved revision. Preserve all versions on conflict. Recover one searchable page with two originals. |
| [#6 Page order and recovery](https://github.com/aaronspindler/Spindle/issues/6) | #5 | Insert 1 and 3, then 2. Verify previous and next links and backlinks after repeat export. Preserve personal text and links. Run the release check below. |

**Boundary.** #4 includes literal search of approved page text. Ranked
full-text search, richer filters and semantic search stay in v0.2.
One-way export detects external edits. It does not continuously sync a
vault. Defer QR labels, batch capture, PDF imports and automatic segmentation.

**Risk and testing.** Silent data loss matters more than recognition speed.
Use synthetic images, a fake provider and isolated directories in automation.
Run the [private evaluation](architecture/ai-providers.md) separately.
If no model qualifies, record the manual default and still test the optional
draft workflow. A pilot decision alone cannot complete #4.

### Decisions still open

- With #1, choose upload limits, the HEIC fallback, private storage location
  and the private phone test route. Test them on the intended device.
- Before #2 updates existing files, verify the destination filesystem can
  recover from an interrupted or concurrent replacement. Otherwise stop on
  change and offer a separate proposal.
- Use the #3 timing and accuracy results to choose a default, if any.
  Select a durable job runner at #4 after testing crash recovery.
- Before #6, agree the backup interval, retention and acceptable recovery
  time. Rehearse restoration against those limits.

### v0.1 release check

From a clean install, process all 20 pilot pages using the chosen workflow.
Find a preselected phrase from each approved transcript in Obsidian, open
all 20 originals and follow notebook order. Exercise corrections, rescans
and vault conflicts. [Restore](deployment/backup-and-restore.md) the database,
originals and exported vault into a clean stack. Compare hashes and reproduce
the same Markdown and image files. Finish when all six issues' checks pass
and the release evidence records aggregate outcomes with no unresolved data
loss or access failures. Keep the pilot, vault and backups private.

## v0.2 — Intelligent discovery

**Goal and dependencies.** Find an idea across notebooks even when the writer
forgets the words. Use v0.1 approved revisions, stable source references and
a second notebook to evaluate retrieval.

**Scope.** Keep literal search for exact names and numbers. Add PostgreSQL
full-text ranking, notebook, date and page filters, passage embeddings,
semantic and hybrid search, automatic tag suggestions and related passages.
Defer entity merging, graph visualization and external search infrastructure.

**Exit checks.** Compare keyword, semantic and hybrid top-five results on
[hand-labeled examples](architecture/search-and-retrieval.md). For five
differently worded pairs, aim to retrieve at least four partners in the
top five. Record misses and show evidence for every suggestion. Verify
corrections invalidate stale results, filters respect ownership, keyword
search survives a model outage and rejecting a suggestion leaves the vault
unchanged. Complete when results meet the target and only accepted suggestions
become permanent links. The main risks are stale vectors and plausible but
irrelevant links.

## v0.3 — Connected knowledge

**Goal and dependencies.** Follow a person, project or idea through the
archive using the approved passages and review controls from v0.2.

**Scope.** Extract entities, resolve reviewed aliases, store typed links and
build topic pages. Automatically link unambiguous matches under reviewed
rules. Show a graph and equivalent list. Exclude automatic merging of
ambiguous names, self-reinforcing suggestions and a separate graph service.

**Exit checks.** Test aliases, namesakes, rejection, repeated extraction and
permission boundaries. Trace each link to its evidence in the graph and
keyboard-accessible list. Verify approved links in the Obsidian graph and
check that re-export preserves the writer's own links. Finish when
unambiguous links appear once and ambiguous matches wait for review. False
identity merges and accidental disclosure through neighboring nodes are the
main risks.

## v0.4 — Integrations and automation

**Goal and dependencies.** Reduce repeated transfers for someone already
using the file workflow across two notebooks. Require tested conflict
recovery, stable IDs and scoped access before adding integrations.

**Scope.** Improve Obsidian export and conflict resolution. Evaluate watched
folders, a limited API, webhooks and optional Model Context Protocol (MCP)
access one use case at a time. No required plugin, unrestricted filesystem
access or unattended two-way overwrite.

**Exit checks.** For each selected integration, exercise partial files,
duplicate and out-of-order delivery, loss of access, outages and restart
as applicable. Revoke access and verify subsequent reads or deliveries
stop. Complete when replay cannot duplicate a scan or overwrite a user edit
and disabling all integrations still allows local capture, review and search.
Risks include feedback loops and sending private material to an unintended
destination.

## Future directions

**Goal and dependencies.** Use an established personal archive to answer a
question, revisit recurring concepts or see change over time. Depend on
source-linked retrieval and measured demand for additional capture methods.

**Candidates.** Conversational retrieval, timelines, recurring concepts,
knowledge synthesis, QR labels, multi-page capture and scanned document
imports. Keep interpretations separate from the writer's words. Native apps,
two-way sync, shared notebooks and an Obsidian plugin remain deferred until
the file workflow has been used on a second notebook. Reassess each proposal
against that experience before scheduling it.

**Decision checks.** Prototype one need against a baseline. For synthesis,
test ambiguous dates, absent evidence and citations back to accessible pages.
For capture, compare effort and recovery after partial import against one
photo at a time. Advance only proposals with demonstrated benefit and
recoverable originals. False memories and added capture friction are reasons
to stop an experiment.

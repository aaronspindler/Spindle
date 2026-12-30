# Finding pages and following connections

**Proposed design.** PostgreSQL and the vector extension are installed by the
development stack. No search index, embedding model or graph exists yet.
The [roadmap](../roadmap.md) separates literal lookup in v0.1, discovery in
v0.2 and connected topics in v0.3.

## One searchable version of each page

For [#4](https://github.com/aaronspindler/Spindle/issues/4), query the current
approved revision on the page. Search the entire text for a literal phrase, name
or identifier. Preserve case, digits, punctuation and spacing after NFC and line
ending normalization. Use a bound substring operation such as PostgreSQL
[`strpos`](https://www.postgresql.org/docs/16/functions-string.html), with an
empty-query guard. `AX-007` differs from `AX-7`, and `%` and `_` are ordinary
characters. A page with three matching lines or two scans still yields one result.
Show the matched text and a route to the source image.

Scope every query, evidence lookup, count and graph expansion to the current owner
and active records before ranking or rendering. An approval immediately replaces
the previous search target. Never return an old match while a new index builds.
Exclude unreviewed attempts, summaries, automatically generated links and
suggestions from the source corpus. Escape snippets as untrusted text.

## Hybrid retrieval in v0.2

1. **Select passages.** Split approved revisions at paragraph or list boundaries.
   Bound long passages by the model input limit. Record page, revision, offsets and
   splitter version on each chunk. Later, map [logical notes](domain-model.md)
   onto these passages. Apply notebook, date and page filters to both candidate sets.
2. **Rank words.** Use a PostgreSQL [full-text configuration](https://www.postgresql.org/docs/16/textsearch-controls.html)
   shared by the `tsvector` and query parser. Start with `simple`, a
   [GIN index](https://www.postgresql.org/docs/16/textsearch-indexes.html) and
   `ts_rank_cd` for proximity. Retain literal lookup for exact queries because
   tokenization can lose punctuation or change words.
3. **Rank meaning.** Encode the query in the same model space as the passages.
   Begin with [pgvector exact nearest neighbors](https://github.com/pgvector/pgvector#indexing)
   using the model's recommended distance. Compare filtered recall and latency
   against that baseline before adding an approximate index. If inference fails,
   show lexical results and indicate that similarity is unavailable.
4. **Combine ranks.** Retrieve a bounded list from each method. For each distinct
   passage, sum `1 / (60 + rank)` over lists where it appears, starting at rank one.
   This [reciprocal rank fusion](https://cormack.uwaterloo.ca/cormacksigir09-rrf.pdf)
   avoids comparing raw distances with text scores. Sort by descending sum, break
   ties by stable ID, then group by page using its best passage. Show why it matched.
   Evaluate an optional reranker only if it improves held-out results.

Version embeddings by owner, source revision and span, text digest, splitter,
model revision, dimensions and normalization. On correction or removal, immediately
exclude obsolete rows by joining to current sources. Rebuild only affected inputs.
For a model change, build a separate version and verify coverage and quality before
switching query and document encoders together. Never mix vector spaces, even if
their dimensions match. Keep literal search available throughout.

## Three independent reasons to connect

| Origin | Example | Evidence and action |
| --- | --- | --- |
| Explicit | The owner links a design note to a test log. | Keep direction, author and time. Treat a Markdown link as explicit only after the owner approves the resolved target. Preserve the external link itself. |
| Entity | Two notes mention the same fountain pen. | Attach each mention to the approved passage and resolved entity. Show the shared entity as the reason. Avoid creating an edge between every pair of mentions. |
| Semantic | “Ink feathers” resembles “lines spread on rough paper”. | Show both passages, model version, distance and rank. Offer a suggestion. Similarity alone grants no permanent link. |

Notebook adjacency comes from physical order. Keep it separate from inferred links
and preserve it when suggestions are dismissed. Never feed generated backlinks,
suggestions or graph popularity back into embedding inputs or evidence counts.

For v0.3, resolve people, organizations, projects, locations, equipment and concepts
against owner-reviewed entities and aliases. Preserve original spelling and offsets.
Normalize a comparison key, then consider type and context. Only a unique confirmed
alias can resolve automatically. If “Atlas” could be a project or a pen, offer both,
creation or dismissal. Never merge records on a name match alone.

Store typed relationships in PostgreSQL with indexed endpoints. Uniqueness covers
owner, kind and endpoints. Preserve direction for directed links and order endpoints
by stable ID for symmetric pairs. Reject self-suggestions. Keep separate evidence
per origin, source revision, span and method version so reruns add no duplicate
links. Record confidence with its method and scale. Label a similarity score as
such and reserve probabilities for calibrated estimates.

Record approval or rejection with actor, time and evidence. Suppress rejected
suggestions on rerun unless the evidence materially changes. Invalidate stale
machine evidence after edits. Retain manual links and flag unsupported approvals
for review. Only approved discovery links may enter
[generated Markdown](obsidian-integration.md).
Rejection must leave vault bytes untouched. Bound graph neighborhoods by depth
and count, track visited IDs and expose the same evidence in a keyboard-accessible list.

## Evidence before adding infrastructure

- **Relevance.** Freeze five labeled page pairs with different wording and include
  unrelated distractors. Query one fixed side per pair and exclude the source
  page. Compare keyword, vector and hybrid top-five lists on the same corpus.
  Target at least four partners found in five trials. Also test exact identifiers,
  corrected names, owner isolation and a rejected suggestion surviving reindexing.
- **Graph correctness.** Exercise an ambiguous alias, a cycle, a symmetric pair in
  both orders and two origins for the same link. Verify accepted links in a
  disposable Obsidian graph and preserve manual links on re-export.
- **Proposed review thresholds.** On representative self-hosted hardware,
  record corpus size, filters, concurrency and query plans.
  After tuning indexes and bounds, investigate a separate search service if p95
  database retrieval exceeds 500 ms, or a graph database if p95 two-hop traversal
  for up to 100 nodes exceeds one second, across three runs of 100 queries each.
  Time model calls separately. Adopt another store only if a prototype meets the
  target, preserves relevance and access controls, and can be rebuilt from
  PostgreSQL within the agreed restore budget.

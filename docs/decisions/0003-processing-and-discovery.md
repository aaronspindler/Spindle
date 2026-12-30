# ADR 0003 — Keep recognition optional and discovery local

**Status** — Accepted boundaries. PostgreSQL and pgvector are in place.
The worker, model and ranking choices remain proposals.

## Context

An accurate-looking draft can omit a line. Inference can fail partway through
review. A similar passage does not establish a relationship. The existing
database can keep reviewed data and its indexes under the same ownership rules.

## Decision

Use manual review as the baseline. Put each required model capability behind
a narrow adapter, keep provenance and run recognition outside the request.
Prefer local execution. Require explicit permission for hosted inference.
Use PostgreSQL for literal search, later full-text ranking, pgvector and
typed edges. Keep explicit, entity and semantic evidence distinguishable.

## Alternatives considered

Binding to a single hosted API would make availability, cost and disclosure
part of capture. A common interface for all models would obscure different
input and output contracts. External vector, graph and search stores each
add access synchronization, freshness and restore obligations.

## Consequences

No model is needed for the [first slice](../plans/first-vertical-slice.md).
At issue #4 compare a persistent database worker with Celery and a broker
such as Redis or Valkey. Require recoverable claims, safe retries and visible
failures before adopting either. Keep ranking quality separate from latency.

## Revisit when

Choose a transcription default only after the [private pilot](../architecture/ai-providers.md).
Reconsider separate stores only against [measured thresholds](../architecture/search-and-retrieval.md).
Evaluate Cytoscape.js or Sigma.js when a tested graph interaction needs a
renderer and an equivalent accessible list exists.

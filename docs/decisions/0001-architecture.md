# ADR 0001 — One self-hosted Django application

**Status** — Accepted. The web and database scaffold exists. Product UI and
worker choices remain ahead.

## Context

One person should be able to operate a private notebook archive. The first
writes come from a phone browser and must be understandable after partial
failure. The existing project already has Django auth, admin, migrations,
templates and a tested Compose setup.

## Decision

Keep a modular monolith, one Python toolchain, one schema and a small
self-hosted service set. Use Django's forms, sessions, routing and templates
with local CSS and [design tokens](../../DESIGN.md). Keep links and forms
usable before adding interaction. A future worker runs the same domain code.
Keep development on loopback. Treat production hardening as separate work.

## Alternatives considered

A separate API and client would duplicate validation and introduce a build
chain before the first form. Independently deployed services would require
service authentication, coordinated releases and distributed recovery.
A hosted-only product would exclude owners who keep their pages local.

## Consequences

One change can update a form, transaction and tests together. Domain owners
must keep views thin and avoid one oversized core app. Add HTMX for proven
round-trip friction or Alpine.js for bounded client state. Use plain CSS
until repeated component work justifies Tailwind's build step. No frontend
runtime is required today.

## Revisit when

A measured workload needs independent scaling or isolation that a separate
process cannot supply, or user testing shows progressive enhancement cannot
support a required offline workflow. Record the operational cost of a split.

# Spindle handbook

New to the repository? [Run the scaffold](development/getting-started.md),
read the [product journeys](product/requirements.md) and follow the
[first slice](plans/first-vertical-slice.md) from a phone photograph to a
readable file. Coding agents start with [Keep Spindle simple](../AGENTS.md#keep-spindle-simple).
See [Spindle skills and reviewers](development/agents.md) for example prompts.

## Know what exists

| Question | Start here |
| --- | --- |
| What can I run today? | [Project status](../README.md), [setup and troubleshooting](development/getting-started.md), [configuration and hosting limits](deployment/configuration.md) |
| What changes next? | [Roadmap and issue dependencies](roadmap.md), [development plans](plans/README.md), [issue #1 prompt](plans/first-vertical-slice.md#codex-prompt-for-issue-1) |
| Which choices are settled? | [Architecture overview](architecture.md) and [decision records](decisions/README.md) |
| How should a change look and behave? | [Design specification](../DESIGN.md), [offline component sheet](design/index.html) and [shared CSS tokens](../spindle/core/static/core/tokens.css) |
| How do I contribute safely? | [Contributing](../CONTRIBUTING.md), [engineering conventions](development/coding-standards.md), [testing](development/testing.md) and [private reporting](../SECURITY.md) |

The [changelog](../CHANGELOG.md) records implemented work. An accepted
decision constrains future changes. A proposed design describes how an issue
might be solved. Future milestones and open questions carry no delivery date.

## Follow a page through the proposed archive

1. [Identity and data ownership](architecture/domain-model.md) distinguishes
   physical pages, scans, reviewed text and logical notes.
2. [Processing and recovery](architecture/processing-pipeline.md) covers
   ingestion, jobs and delayed results. [Providers and the private pilot](architecture/ai-providers.md)
   defines how to evaluate handwriting recognition.
3. [Search and the knowledge graph](architecture/search-and-retrieval.md)
   separates literal lookup, passage ranking and relationship evidence.
4. [Markdown and Obsidian](architecture/obsidian-integration.md) describes
   portable files, publication and conflict handling.
5. [Security and privacy](architecture/security-and-privacy.md) and
   [backup and restore](deployment/backup-and-restore.md) apply across the
   workflow. Only the database drill applies to today's scaffold.

Keep each rule in its owning guide. Link to it from related documents.
Change the implementation, instructions, tests and decision status together
when a proposal becomes working behavior.

# Plan for a user outcome

Replace these prompts with concrete choices. Omit irrelevant sections.

## Scope and status

- What is the status, linked issue, release and next independently testable
  increment? Which existing issue checks constrain it?
- What can the writer do afterwards? What stays out? Name a synthetic example
  that another contributor can reproduce.
- Which code, guidance, decisions and prerequisites have you checked?
  Which unresolved choice could change the plan?

## Data and behavior

- Which record or file is authoritative before and after the change? Identify
  the owner, permission checks, stable IDs and data that may leave the host.
- What happens on duplicate submission, two concurrent edits, a late result
  or a restart between filesystem and database writes?
- What will the user see on a phone, with a keyboard, and during failure or
  recovery? Include the path without optional integrations.

## Implementation order

For each increment, name the owning code, any migration or configuration,
the behavior to test first, the implementation boundary and a stop condition.
Explain how the next increment depends on the evidence from this one.

## Verification and recovery

- Map each acceptance check to a test or an explicit manual observation.
  Identify synthetic fixtures, real services, fakes and isolation boundaries.
- Explain how to resume or roll back without deleting originals, losing
  edits or exposing private files. Specify any required restore rehearsal.
- Record actual checks and results separately from planned checks. Identify
  untested cases, remaining risks, documentation changes and the next action.

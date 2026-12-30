---
name: spindle-tests
description: Add focused Django regression tests for a Spindle behavior, access boundary, interrupted operation or retry.
---

# Test a Spindle regression

Start with an observable failure and the closest existing test. Follow the
[testing guide](../../../docs/development/testing.md#choosing-a-test) to
choose the smallest test that reaches the real boundary. For a bug, check
that the regression fails for the expected reason before the fix when feasible.

- For a form error, check that the writer can correct it without retyping
  valid text or choosing the notebook again. Assert the visible outcome
  with the Django client. Leave focus and layout to a browser check.
- For access changes, exercise the actual route with the owner, a second
  account and an anonymous request. Check the response and stored state.
  Enable CSRF checks when testing a write boundary.
- For a retry, inject failure at the relevant handoff. Repeat with the same
  inputs and check identities, counts and bytes. Use separate PostgreSQL
  connections for a race. A sequential retry alone cannot demonstrate safety
  under contention.
- Generate synthetic files under temporary roots. Fake the provider at its
  boundary. Test local work with optional integrations off. Never require
  real notebooks, a personal vault or a paid service.

Run the narrowest Django label from the repository root, for example
`make test TESTS=spindle.core.tests.ConfigurationTests`. Report which failure
the assertions would catch and any separate restart or device check needed.

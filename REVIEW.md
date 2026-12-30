# Reviewing a Spindle change

Start with the requested scope and [repository rules](AGENTS.md). Compare
both base and head commits for a pull request. For local work include the
relevant staged, unstaged and new files. Recheck the comparison if either
side moves. On a second review, verify prior findings against the current
code and avoid duplicate feedback.

Follow the changed behavior from its caller to its effects. Use the
questions that apply to the change.

- **Access and privacy.** Can an anonymous request or another owner see a
  file, a count, a job result or an error containing private data? Trace
  writes through CSRF and ownership checks. Check logs and any outbound
  payload against the [privacy boundaries](docs/architecture/security-and-privacy.md).
- **Recovery.** What happens on a replay, competing write, interrupted file
  publication or failed commit? Check database constraints, migration safety
  and which bytes survive. Protect [originals and corrections](docs/architecture/domain-model.md)
  and preserve edits made outside Spindle.
- **Self-hosting.** What must one person now install, configure, upgrade
  or restore? Can the existing stack do the job? Check that local work can
  continue with optional integrations off.
- **Design.** Is the ink easy to read and the next action clear? Can the
  writer finish on a phone, by keyboard and without scripts? Follow a
  failed save through retry. Check that the writer keeps their place and
  text and can tell what was saved. Compare with [DESIGN.md](DESIGN.md).
- **Scope and evidence.** Can a layer, setting or step be removed while
  keeping the required behavior and safeguards? Which
  [test](docs/development/testing.md) would fail if the behavior regressed?
  Distinguish proposals from working features and local checks from hosted
  or device results.

Lead with material findings in priority order. Give the file and line,
trigger, consequence and a specific repair. Skip style preferences and
unrelated debt. State what was reviewed, including any gaps, even when
there are no findings. Keep examples synthetic. Review alone does not
authorize edits, posting feedback or resolving threads.

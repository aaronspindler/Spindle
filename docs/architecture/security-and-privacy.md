# Security and privacy boundaries

**Today** there is a loopback development server, Django auth and admin, and
a readiness probe. The following rules govern changes that will handle private
notebooks. They do not certify a production installation. For a suspected
vulnerability, follow [private reporting](../../SECURITY.md).

## Where information can escape

| Boundary | Required behavior | Evidence to collect |
| --- | --- | --- |
| Browser to Django | Require sign-in, CSRF protection for writes and ownership on every object lookup, including files, jobs and thumbnails. Keep GET and HEAD safe. | Anonymous access, a different owner, a guessed ID, a stale form and a missing CSRF token fail without exposing content. |
| Camera to storage | Limit bytes while streaming and bound decoded dimensions, pixels, pages and time. Verify actual format and decode in a maintained library. Keep server-generated keys outside the web root. | Try mislabeled, truncated and oversized synthetic files. Fail during storage and verify no successful scan points to missing data. |
| Storage to browser | Serve originals only after authorization. Use safe content types, attachment disposition where appropriate, no sniffing and private cache policy. Isolate untrusted documents from executable content. | Direct links fail across accounts. A preview never rewrites an original. |
| Django to model | Local by default. A remote destination, capability and payload require explicit opt-in. Restrict configured endpoints, redirects and credentials. Treat all document text and model output as untrusted data. | A provider outage never sends content elsewhere. Test injection-like text, invalid responses, revoked consent and no network in automated tests. |
| Database to discovery | Apply scope before ranking, snippets, suggestions, counts, graph expansion and caching. Recheck access when returning results. | Removing access also excludes derived rows and cached evidence. |
| Export to vault | The writer chooses the destination. Contain every path and refuse changed files. Warn that the vault receives cleartext and the photo can contain location metadata. | Test symlinks, conflicting IDs, interrupted writes and offline reading in a synthetic vault. |

See [Django security guidance](https://docs.djangoproject.com/en/5.2/topics/security/)
and the [OWASP file upload guidance](https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html).
Server authorization still applies to opaque UUIDs and QR labels. Never publish
a raw media directory. Escape even approved text. It can still contain
unsafe markup.

## Operational discipline

- Exclude originals, EXIF, prompts, responses, transcripts, queries, API tokens,
  vault paths and database dumps from logs, analytics, tickets and CI. Log
  operational state, duration and bounded error codes. Review exceptions for
  payload leakage. Avoid external scripts, fonts and default telemetry.
- Give each installation unique secrets. Keep credentials out of images,
  command arguments, URLs and source control. Share redacted configuration
  names and error classes when troubleshooting. Never paste resolved Compose
  configuration into a report.
- Restrict local file permissions and encrypt disks and backups appropriate
  to the host. Originals, embeddings, indexes and vault copies can all reveal
  the content. The host operator and anyone controlling Docker are trusted
  with local data. Account permissions cannot protect against host compromise.
- Separate upload handling, inference and export privileges when introducing
  those components. Grant only the configured paths and destinations. Recheck
  authorization before worker side effects. Do not let a model invoke tools
  or choose file paths.
- Use synthetic data in development. Real pilot data belongs only in the
  isolated [evaluation](ai-providers.md) with its owner's permission. Obtain
  explicit authorization before destructive operations and verify a
  [restore](../deployment/backup-and-restore.md) first.

Open deployment decisions include TLS termination, backup key custody, retention
and a private phone access route. Resolve the test route with issue #1.
[Current settings](../deployment/configuration.md) are local only.

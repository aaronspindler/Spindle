# Backup and recovery

## Exercise the current database

Today the only application state in Compose is PostgreSQL, including any
Django accounts. `make down` retains the named volume. A volume on the same
machine is not an independent backup. Keep the installation's secrets secure
and separate from the dump.

This drill uses **synthetic development data only**. Start with `make up`.
Use a single shell at the repository root with a private temporary directory.
Use only your own trusted dump. Stop if any command fails. The temporary copy
is for checking restore behavior and will not provide long-term protection.

```sh
snapshot=$(mktemp -d "${TMPDIR:-/tmp}/spindle-drill.XXXXXXXX")
(
  set -eu
  umask 077
  docker compose exec -T db pg_dump -U spindle -d spindle -Fc > "${snapshot:?}/database.dump"
  docker compose exec -T db pg_restore --list < "$snapshot/database.dump" > "$snapshot/contents.txt"
)
```

Restore into a fresh, uniquely named Compose project with its own database
volume. Start only the database. A normal web startup would migrate it before
restoration. Use the same checkout and local settings. Compare the two
migration counts, verify the vector result is `1` and check for pending
migrations. These steps do not write to the source database.

```sh
drill="spindle-drill-$(openssl rand -hex 8)"
docker compose -p "$drill" up --detach --wait db
docker compose -p "$drill" exec -T db pg_restore --single-transaction --no-owner --no-privileges -U spindle -d spindle < "$snapshot/database.dump"
docker compose exec -T db psql -U spindle -d spindle -Atc "SELECT count(*) FROM django_migrations"
docker compose -p "$drill" exec -T db psql -U spindle -d spindle -Atc "SELECT count(*) FROM django_migrations"
docker compose -p "$drill" exec -T db psql -U spindle -d spindle -Atc "SELECT '[1,0]'::vector <-> '[1,1]'::vector"
docker compose -p "$drill" run --rm --build -T web python manage.py migrate --check
docker compose -p "$drill" down
```

The last command keeps the drill volume. Record `$drill` and `$snapshot`
for cleanup. Remove only verified disposable copies when authorized.
A failed restore should be investigated in isolation. Never retry over the
source data. See PostgreSQL's [pg_dump](https://www.postgresql.org/docs/16/app-pgdump.html)
and [pg_restore](https://www.postgresql.org/docs/16/app-pgrestore.html) guidance.

## Complete archive requirements for v0.1

This is the recovery contract for [issue #6](https://github.com/aaronspindler/Spindle/issues/6).
The archive paths, scheduling and restore tooling do not exist yet. Extend
this guide when each new persistent store is introduced.

1. **Define the recovery point.** Choose acceptable data loss and downtime
   with the operator. Record application revision, image digests, database
   and extension versions, migrations and the backup time. Pause uploads,
   edits, workers, exports and external vault sync. Drain writes or record
   incomplete operations. A database snapshot alone cannot freeze the files.
2. **Capture one consistent set.** Include PostgreSQL, every private original
   and attachment, the entire affected vault including personal additions,
   configuration and the credentials or key references needed to recover.
   Include file paths, lengths, SHA-256 digests and counts in a private
   manifest. Back up secrets separately with controlled access. Confirm all
   sources succeeded before marking the set usable and resuming writes.
3. **Protect it.** Encrypt independent copies, separate at least one from
   the host and test key recovery. Set a retention period and regular drill
   cadence before relying on the archive. Avoid logging paths or content.
4. **Restore in isolation.** Use empty storage, matching software and no
   external delivery. Restore the database and files from the same set,
   reapply access controls and check references in both directions. Pause on
   missing objects, digest changes, unexpected owners or unresolved export
   operations. Keep the source and previous known-good copy intact.
5. **Prove recovery.** Compare the manifest, open each of 20 pilot originals
   and find its chosen phrase in the vault. Check revisions, notebook order,
   personal links, the corrected name and both images of the rescanned page.
   Rebuild disposable indexes. Re-export unchanged pages into an isolated
   copy and compare bytes and modification times. Confirm a conflict still
   stops publication. Record aggregate success, duration and failures only.

Do not switch writers to a restored instance until identity, permissions,
files and history agree. Reconcile pending jobs before re-enabling processing
or sync. Preserve both versions for investigation on any discrepancy.

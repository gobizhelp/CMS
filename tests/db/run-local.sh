#!/usr/bin/env bash
# Apply Supabase migrations against a temp Postgres database and run the RLS
# smoke test. Designed to run in CI or on a dev machine that has Postgres but
# NOT Docker / supabase CLI. For full local dev, prefer `supabase start` and
# `supabase db reset`.
#
# Prereqs:
#   - postgresql server reachable as a superuser (default: `sudo -u postgres psql`).
#     Override with PSQL env var, e.g. PSQL='psql -U postgres -h localhost'.
set -euo pipefail

PSQL_CMD=${PSQL:-"sudo -nu postgres psql"}
DB="cms_test_$$"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")"/../.. && pwd)"
PGOPTS=(-v ON_ERROR_STOP=1 -X -q)

cleanup() { eval "$PSQL_CMD ${PGOPTS[*]} -c 'drop database if exists ${DB};'" >/dev/null 2>&1 || true; }
trap cleanup EXIT

run() {
  echo "→ $1"
  eval "$PSQL_CMD ${PGOPTS[*]} -d $DB -f \"$1\"" >/dev/null
}

echo "→ create database $DB"
eval "$PSQL_CMD ${PGOPTS[*]} -c 'create database ${DB};'" >/dev/null

run "$ROOT/tests/db/auth-storage-stubs.sql"

for f in "$ROOT"/supabase/migrations/*.sql; do
  run "$f"
done

run "$ROOT/supabase/tests/rls-cross-tenant.sql"

echo "✔ migrations apply clean and cross-tenant RLS holds."

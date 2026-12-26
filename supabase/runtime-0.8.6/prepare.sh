#!/bin/bash
# Keep the PostgreSQL configuration and Vault key on the same movable
# volume as the database. Start only with a complete cluster or empty data.
set -Eeuo pipefail
umask 077
die() { echo "Supabase data check failed: $*" >&2; exit 1; }
cd /state
for directory in db config storage snippets functions; do
  [[ ! -L "$directory" ]] || die "unexpected link at $directory"
  mkdir -p "$directory"
done

if [[ ! -f .prepared ]]; then
  [[ -z $(find db storage -mindepth 1 -print -quit) && ! -e config/pgsodium_root.key ]] ||
    die 'Unmarked data found. Restore the complete app data folder'
  cp -a /etc/postgresql-custom/. config/
  cp -a /defaults/hello functions/
  cp /defaults/deno.jsonc functions/
  chown -R postgres:postgres db config
  chmod 0700 db config
  chown 1000:1000 snippets functions
  chmod 0755 snippets functions storage
  chmod 0644 functions/deno.jsonc
  printf '17\n' > .prepared.tmp
  mv .prepared.tmp .prepared
fi

[[ $(cat .prepared) == 17 && -f config/supautils.conf ]] || die 'Missing or incompatible PostgreSQL configuration'
if [[ -f db/PG_VERSION ]]; then
  [[ $(cat db/PG_VERSION) == 17 && -s db/global/pg_control ]] || die 'Expected a complete PostgreSQL 17 database'
  [[ -s config/pgsodium_root.key ]] || die 'Restore the matching database encryption key before starting'
elif [[ -e config/.started || -e config/pgsodium_root.key ]]; then
  die 'Missing previously initialized database'
fi

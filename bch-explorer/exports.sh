export APP_BCH_EXPLORER_IP="10.21.22.62"

# The explorer's MariaDB logins, unique to this Umbrel. Version 1.0.0 used
# fixed passwords on a database other apps on the network can reach; the
# db-login service moves existing installs over on their next start.
export APP_BCH_EXPLORER_DB_PASS="$(derive_entropy "bch-explorer-db-pass")"
export APP_BCH_EXPLORER_DB_ROOT_PASS="$(derive_entropy "bch-explorer-db-root-pass")"

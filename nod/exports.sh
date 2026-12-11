export APP_NOD_POSTGRES_PASSWORD="$(derive_entropy "${app_entropy_identifier}-postgres-password")"

# Nod encrypts saved logins and API keys with NOD_VAULT_KEY: exactly 32 bytes,
# base64-encoded. derive_entropy gives 32 bytes as hex, so re-encode them.
nod_vault_hex="$(derive_entropy "${app_entropy_identifier}-vault-key")"
export APP_NOD_VAULT_KEY="$(printf "$(printf '%s' "${nod_vault_hex}" | sed 's/../\\x&/g')" | base64 | tr -d '\n')"
unset nod_vault_hex

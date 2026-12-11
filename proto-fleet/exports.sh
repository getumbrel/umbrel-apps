export APP_PROTO_FLEET_DB_PASSWORD="$(derive_entropy "${app_entropy_identifier}-postgres-password")"
export APP_PROTO_FLEET_AUTH_SECRET="$(derive_entropy "${app_entropy_identifier}-auth-secret")"
export APP_PROTO_FLEET_MASTER_KEY="$(printf '%s' "$(derive_entropy "${app_entropy_identifier}-master-key")" | openssl dgst -sha256 -binary | base64 | tr -d '\r\n')"

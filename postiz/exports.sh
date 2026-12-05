export APP_POSTIZ_DB_PASSWORD="$(derive_entropy "${app_entropy_identifier}-postgres-password")"
export APP_POSTIZ_TEMPORAL_DB_PASSWORD="$(derive_entropy "${app_entropy_identifier}-temporal-postgres-password")"

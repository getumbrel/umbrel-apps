export APP_KOEL_APP_KEY="$(derive_entropy "${app_entropy_identifier}-app-key" | head -c32)"
export APP_KOEL_DB_PASSWORD="$(derive_entropy "${app_entropy_identifier}-db-password")"

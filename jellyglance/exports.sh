export APP_JELLYGLANCE_DB_PASSWORD="$(derive_entropy "${app_entropy_identifier}-db-password")"
export APP_JELLYGLANCE_JWT_SECRET="$(derive_entropy "${app_entropy_identifier}-jwt-secret")"

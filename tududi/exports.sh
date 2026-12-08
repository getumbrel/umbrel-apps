export APP_TUDUDI_DB_PASSWORD="$(derive_entropy "${app_entropy_identifier}-db-password")"
export APP_TUDUDI_SESSION_SECRET="$(derive_entropy "${app_entropy_identifier}-session-secret")"

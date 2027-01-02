# Never change these labels after release. Existing keys can only be decrypted with the same encryption key.
export APP_BUNKER46_ENCRYPTION_KEY="$(derive_entropy "${app_entropy_identifier}-encryption-key")"
export APP_BUNKER46_JWT_SECRET="$(derive_entropy "${app_entropy_identifier}-jwt-secret")"
export APP_BUNKER46_JWT_REFRESH_SECRET="$(derive_entropy "${app_entropy_identifier}-jwt-refresh-secret")"
export APP_BUNKER46_POSTGRES_PASSWORD="$(derive_entropy "${app_entropy_identifier}-postgres-password")"
export APP_BUNKER46_REDIS_PASSWORD="$(derive_entropy "${app_entropy_identifier}-redis-password")"

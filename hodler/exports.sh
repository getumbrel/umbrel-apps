# Independent, stable secrets derived from the Umbrel seed (64 hex characters each).
export APP_HODLER_DB_PASSWORD="$(derive_entropy "${app_entropy_identifier}-postgres-password")"
export APP_HODLER_JWT_SECRET_KEY="$(derive_entropy "${app_entropy_identifier}-jwt-secret-key")"
export APP_HODLER_API_KEY_ENCRYPTION_KEY="$(derive_entropy "${app_entropy_identifier}-api-key-encryption-key")"

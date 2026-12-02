export APP_TELA_PORT="8780"

# These must never change: a new API key secret invalidates every access token,
# and a new share secret invalidates every share link.
export APP_TELA_POSTGRES_PASSWORD="$(derive_entropy "${app_entropy_identifier}-postgres-password")"
export APP_TELA_SHARE_SECRET="$(derive_entropy "${app_entropy_identifier}-share-secret")"
export APP_TELA_API_KEY_SECRET="$(derive_entropy "${app_entropy_identifier}-api-key-secret")"

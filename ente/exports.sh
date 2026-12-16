export APP_ENTE_API_PORT="4281"
export APP_ENTE_STORAGE_PORT="4282"
export APP_ENTE_ALBUMS_PORT="4283"

# umbrelOS fills templates with envsubst, which would empty nginx's own $variables in https-redirect.conf.template.
export APP_ENTE_NGINX_DOLLAR='$'

export APP_ENTE_DB_PASSWORD="$(derive_entropy "${app_entropy_identifier}-db-password")"
export APP_ENTE_STORAGE_PASSWORD="$(derive_entropy "${app_entropy_identifier}-storage-password")"
export APP_ENTE_ENCRYPTION_KEY="$(derive_entropy "${app_entropy_identifier}-encryption-key" | head -c 32 | base64 | tr -d '\n')"
export APP_ENTE_HASH_KEY="$(derive_entropy "${app_entropy_identifier}-hash-key" | head -c 64 | base64 | tr -d '\n')"
export APP_ENTE_JWT_SECRET="$(derive_entropy "${app_entropy_identifier}-jwt-secret" | head -c 32 | base64 | tr -d '\n' | tr '+/' '-_')"

export APP_MADE_AND_PAID_KEY="base64:$(derive_entropy "${app_entropy_identifier}-app-key" | openssl dgst -sha256 -binary | base64)"
export APP_MADE_AND_PAID_POSTGRES_PASSWORD="$(derive_entropy "${app_entropy_identifier}-postgres-password")"
export APP_MADE_AND_PAID_STORAGE_SECRET="$(derive_entropy "${app_entropy_identifier}-storage-secret")"
export APP_MADE_AND_PAID_PDF_PASSWORD="$(derive_entropy "${app_entropy_identifier}-pdf-password")"

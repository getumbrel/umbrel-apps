# The master key every encryption key and database password of the stack is
# derived from (64 hex characters, 32 bytes), stable for this install.
export APP_CYBEDEFEND_SECRET_KEY="$(derive_entropy "${app_entropy_identifier}-secret-key")"

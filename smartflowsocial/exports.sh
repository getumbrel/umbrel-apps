# Umbrel sources this file and derives independent stable credentials from its device seed.
export SFS_POSTGRES_PASSWORD="$(derive_entropy "${app_entropy_identifier%-seed}-postgres")"
export SFS_SESSION_SECRET="$(derive_entropy "${app_entropy_identifier%-seed}-session")"
export SFS_CRON_SECRET="$(derive_entropy "${app_entropy_identifier%-seed}-cron")"
export SFS_METRICS_TOKEN="$(derive_entropy "${app_entropy_identifier%-seed}-metrics")"
export SFS_WALLET_ENCRYPTION_KEY="$(derive_entropy "${app_entropy_identifier%-seed}-wallet-encryption")"
export SFS_BROADCAST_UNSUBSCRIBE_SECRET="$(derive_entropy "${app_entropy_identifier%-seed}-broadcast-unsubscribe")"

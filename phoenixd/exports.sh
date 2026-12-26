export APP_PHOENIXD_DB_ADMIN="$(derive_entropy "app-${EXPORTS_APP_ID}-postgres-admin")"
export APP_PHOENIXD_DB="$(derive_entropy "app-${EXPORTS_APP_ID}-postgres-dashboard")"
# Preserve nginx, shell and Prisma variables during Umbrel's envsubst pass.
export APP_PHOENIXD_DOLLAR='$'

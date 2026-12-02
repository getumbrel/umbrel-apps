# The data marker ships with fresh installs. Umbrel preserves existing data on
# update, so community installations keep the passwords their databases expect.
if [[ -f "${EXPORTS_APP_DATA_DIR}/postiz/config/split-database-passwords" ]]; then
  export APP_DENNY_POSTIZ_DB_PASSWORD="$(derive_entropy "${app_entropy_identifier}-postgres-password")"
  export APP_DENNY_POSTIZ_TEMPORAL_DB_PASSWORD="$(derive_entropy "${app_entropy_identifier}-temporal-postgres-password")"
else
  export APP_DENNY_POSTIZ_DB_PASSWORD="$(derive_entropy "${app_entropy_identifier}")"
  export APP_DENNY_POSTIZ_TEMPORAL_DB_PASSWORD="${APP_DENNY_POSTIZ_DB_PASSWORD}"
fi

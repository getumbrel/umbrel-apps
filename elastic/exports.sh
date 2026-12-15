export APP_ELASTIC_KIBANA_PASSWORD="$(derive_entropy "${app_entropy_identifier}-kibana-system-password")"
export APP_ELASTIC_SAVED_OBJECTS_KEY="$(derive_entropy "${app_entropy_identifier}-saved-objects-key")"
export APP_ELASTIC_SESSION_KEY="$(derive_entropy "${app_entropy_identifier}-session-key")"
export APP_ELASTIC_REPORTING_KEY="$(derive_entropy "${app_entropy_identifier}-reporting-key")"

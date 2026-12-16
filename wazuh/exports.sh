# Wazuh 5 bootstrap credentials require all four character classes.
wazuh_dashboard_secret="$(derive_entropy "${app_entropy_identifier}-kibanaserver-password")"
export APP_WAZUH_DASHBOARD_PASSWORD="Umbrel1.${wazuh_dashboard_secret:0:32}"
wazuh_bootstrap_secret="$(derive_entropy "${app_entropy_identifier}-v5-bootstrap-password")"
export APP_WAZUH_BOOTSTRAP_PASSWORD="Umbrel1.${wazuh_bootstrap_secret:0:32}"
wazuh_indexer_manager_secret="$(derive_entropy "${app_entropy_identifier}-v5-indexer-manager-password")"
export APP_WAZUH_INDEXER_MANAGER_PASSWORD="Umbrel1.${wazuh_indexer_manager_secret:0:32}"
wazuh_wui_secret="$(derive_entropy "${app_entropy_identifier}-v5-wui-password")"
export APP_WAZUH_WUI_PASSWORD="Umbrel1.${wazuh_wui_secret:0:32}"

# The Wazuh API only accepts passwords with upper case, lower case, digit and symbol characters.
wazuh_api_secret="$(derive_entropy "${app_entropy_identifier}-api-password")"
export APP_WAZUH_API_PASSWORD="Umbrel1.${wazuh_api_secret:0:32}"

# Agents enroll by the Umbrel's IP as well as its hostname, so the manager certificate lists the local IPs.
wazuh_local_ips="$(hostname --all-ip-addresses 2> /dev/null)" || wazuh_local_ips=""
export APP_WAZUH_LOCAL_IPS="${wazuh_local_ips}"

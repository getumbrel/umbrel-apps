export APP_MONIZE_POSTGRES_PASSWORD="$(derive_entropy "${app_entropy_identifier}-postgres-password")"
export APP_MONIZE_JWT_SECRET="$(derive_entropy "${app_entropy_identifier}-jwt-secret")"
export APP_MONIZE_ENCRYPTION_KEY="$(derive_entropy "${app_entropy_identifier}-encryption-key")"

# The device's Avahi name and IP addresses as http and https origins, for the backend's list of allowed addresses.
# Avahi's name is included because it becomes umbrel-2.local when two Umbrels share a network, while DEVICE_DOMAIN_NAME stays umbrel.local.
avahi_name="$(busctl --timeout=2 call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2> /dev/null | sed -n 's/^s "\([a-zA-Z0-9.-]*\)"$/\1/p' || true)"
local_urls=""
for host in ${avahi_name%.} $(hostname --all-ip-addresses 2> /dev/null || true); do
  if [[ "${host}" == *:* ]]; then
    host="[${host}]"
  fi
  local_urls+="http://${host}:3663,https://${host}:3663,"
done
export APP_MONIZE_LOCAL_URLS="${local_urls%,}"

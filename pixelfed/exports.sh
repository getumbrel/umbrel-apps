# Use the mDNS name covered by this device's Umbrel LAN certificate.
_pixelfed_mdns=$(busctl --timeout=2s call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([A-Za-z0-9.-]*\)"$/\1/p' || true)
export APP_PIXELFED_HOST="${_pixelfed_mdns:-${DEVICE_DOMAIN_NAME}}"
unset _pixelfed_mdns
export APP_PIXELFED_KEY="base64:$(derive_entropy "app-${EXPORTS_APP_ID}-laravel" | openssl dgst -sha256 -binary | base64)"
export APP_PIXELFED_DB_PASSWORD="$(derive_entropy "app-${EXPORTS_APP_ID}-database")"
export APP_PIXELFED_DB_ROOT="$(derive_entropy "app-${EXPORTS_APP_ID}-database-root")"

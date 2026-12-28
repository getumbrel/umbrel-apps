# Use the mDNS name on the Umbrel HTTPS certificate, including collision suffixes.
_discourse_mdns=$(busctl --timeout=2s call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([A-Za-z0-9.-]*\)"$/\1/p' || true)
export APP_DISCOURSE_HOST="${_discourse_mdns:-${DEVICE_DOMAIN_NAME}}"
export APP_DISCOURSE_DB_PASSWORD="$(derive_entropy "app-${EXPORTS_APP_ID}-database")"
export APP_DISCOURSE_SECRET_KEY="$(derive_entropy "app-${EXPORTS_APP_ID}-cookies" | sha512sum | cut -d " " -f 1)"
unset _discourse_mdns

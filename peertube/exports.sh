# Use the mDNS name on the Umbrel HTTPS certificate, including collision suffixes.
_peertube_mdns=$(busctl --timeout=2s call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([A-Za-z0-9.-]*\)"$/\1/p' || true)
export APP_PEERTUBE_HOST="${_peertube_mdns:-${DEVICE_DOMAIN_NAME}}"
unset _peertube_mdns
# PeerTube accepts passwords of at most 50 characters.
export APP_PEERTUBE_PASSWORD="$(derive_entropy "app-${EXPORTS_APP_ID}-administrator" | cut -c1-32)"
export APP_PEERTUBE_DB_PASSWORD="$(derive_entropy "app-${EXPORTS_APP_ID}-database")"

# Preserve Nginx request variables when umbrelOS renders nginx.conf.template.
export APP_PEERTUBE_DOLLAR='$'

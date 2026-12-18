# Use the hostname covered by Umbrel's LAN certificate, including mDNS suffixes.
_simplex_chat_host=$(busctl --timeout=2s call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([A-Za-z0-9.-]*\)"$/\1/p' || true)
export APP_SIMPLEX_CHAT_HOST="${_simplex_chat_host:-${DEVICE_DOMAIN_NAME}}"
unset _simplex_chat_host

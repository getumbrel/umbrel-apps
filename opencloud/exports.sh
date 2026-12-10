# Use the same mDNS name as the Umbrel HTTPS certificate, including collision suffixes.
_opencloud_mdns=$(busctl --timeout=2s call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([A-Za-z0-9.-]*\)"$/\1/p' || true)
export APP_OPENCLOUD_HOST="${_opencloud_mdns:-${DEVICE_DOMAIN_NAME}}"
unset _opencloud_mdns

# Preserve Nginx variables while Umbrel expands the top-level configuration template.
export APP_OPENCLOUD_DOLLAR='$'

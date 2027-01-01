# The browser opens the explorer via the LAN certificate name, even after an mDNS collision.
_matrix_host=$(busctl --timeout=2s call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([a-zA-Z0-9.-]*\)"$/\1/p' || true)
export APP_MEMPOOL_MATRIX_HOST="${_matrix_host:-${DEVICE_DOMAIN_NAME}}"
unset _matrix_host

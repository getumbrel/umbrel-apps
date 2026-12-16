# Avahi may have chosen a conflict suffix. Use that name for the Umbrel UI.
_hs_fqdn=$(busctl --timeout=2s call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([a-zA-Z0-9.-]*\)"$/\1/p' || true)
export APP_HEADSCALE_HOST="${_hs_fqdn:-${DEVICE_DOMAIN_NAME:-umbrel.local}}"
# A route lookup selects a local address without sending a packet. In
# particular, do not give clients a Docker address or require mDNS support.
_hs_ip=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for (i=1;i<NF;i++) if ($i=="src") {print $(i+1); exit}}' || true)
export APP_HEADSCALE_CLIENT_PORT=37072
export APP_HEADSCALE_URL="http://${_hs_ip:-$APP_HEADSCALE_HOST}:${APP_HEADSCALE_CLIENT_PORT}"
export APP_HEADSCALE_COOKIE="$(derive_entropy "${app_entropy_identifier}-headplane-cookie" | cut -c1-32)"
unset _hs_fqdn _hs_ip

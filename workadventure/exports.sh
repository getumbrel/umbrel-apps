# Use the mDNS name covered by the Umbrel HTTPS certificate, including collision suffixes.
_wa_mdns=$(busctl --timeout=2s call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([A-Za-z0-9.-]*\)"$/\1/p' || true)
export APP_WORKADVENTURE_HOST="${_wa_mdns:-${DEVICE_DOMAIN_NAME}}"
export APP_WORKADVENTURE_LAN_IP="$(ip -j -4 route get 192.0.2.1 2>/dev/null | jq -r '.[0] | .prefsrc // .src // empty' || true)"
export APP_WORKADVENTURE_LIVEKIT_SECRET="$(derive_entropy "app-${EXPORTS_APP_ID}-livekit")"
export APP_WORKADVENTURE_MAP_TOKEN="$(derive_entropy "app-${EXPORTS_APP_ID}-map-token")"
unset _wa_mdns

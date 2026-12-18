# umbrelOS certificates cover the advertised mDNS name and LAN IP. Use separate
# browser origins for the private editor and publicly shared Monographs.
_notes_host=$(busctl --timeout=2s call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([A-Za-z0-9.-]*\)"$/\1/p' || true)
_notes_ip=$(ip -j -4 route get 192.0.2.1 2>/dev/null | jq -r '.[0] | .prefsrc // .src // empty' || true)
export APP_NOTESNOOK_HOST="${_notes_host:-$DEVICE_DOMAIN_NAME}"
export APP_NOTESNOOK_PUBLISH_HOST="${_notes_ip:-$DEVICE_HOSTNAME}"
export APP_NOTESNOOK_S3_PASSWORD="$(derive_entropy "app-${EXPORTS_APP_ID}-attachments")"
unset _notes_host _notes_ip

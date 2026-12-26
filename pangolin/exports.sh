# Match the name on Umbrel's LAN certificate, including mDNS collision suffixes.
_pangolin_host=$(busctl --timeout=2s call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([A-Za-z0-9.-]*\)"$/\1/p' || true)
export APP_PANGOLIN_HOST="${_pangolin_host:-${DEVICE_DOMAIN_NAME}}"
unset _pangolin_host
export APP_PANGOLIN_SECRET="$(derive_entropy "app-${EXPORTS_APP_ID}-seed-server")"
export APP_PANGOLIN_PROVIDER="$(derive_entropy "app-${EXPORTS_APP_ID}-seed-provider")"
# Pangolin accepts exactly 32 lowercase letters or digits for first-run setup.
# Use the first half of the 64 hex digits shown in Umbrel's Default credentials.
export APP_PANGOLIN_SETUP_TOKEN="$(derive_entropy "app-${EXPORTS_APP_ID}-seed-APP_PASSWORD" | cut -c 1-32)"

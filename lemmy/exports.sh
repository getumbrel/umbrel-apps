_lemmy_mdns=$(busctl --timeout=2s call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([A-Za-z0-9.-]*\)"$/\1/p' || true)
export APP_LEMMY_LAN_HOST="${_lemmy_mdns:-${DEVICE_DOMAIN_NAME}}"
unset _lemmy_mdns
# Lemmy supports passwords up to 60 characters.
export APP_LEMMY_ADMIN_PASSWORD="$(derive_entropy "app-${EXPORTS_APP_ID}-admin" | cut -c1-32)"
export APP_LEMMY_DB_PASSWORD="$(derive_entropy "app-${EXPORTS_APP_ID}-database")"
export APP_LEMMY_MEDIA_KEY="$(derive_entropy "app-${EXPORTS_APP_ID}-media")"
# Preserve Nginx request variables when Umbrel renders nginx.conf.template.
export APP_LEMMY_DOLLAR='$'

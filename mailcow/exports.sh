# The first install derives private service credentials from this Umbrel. Keeping
# the service seed with the mail data also permits restoring onto another host.
export APP_MAILCOW_REVISION=4721f2e7060e2bec35f1d8c2d32683d49ea78760
_mailcow_seed_file="${EXPORTS_APP_DATA_DIR:-${EXPORTS_APP_DIR}/data}/service-seed"
if [[ -f "${_mailcow_seed_file}" ]]; then
  IFS= read -r APP_MAILCOW_SEED < "${_mailcow_seed_file}"
else
  APP_MAILCOW_SEED="$(derive_entropy "app-${EXPORTS_APP_ID}-mailcow-services")"
fi
[[ "${APP_MAILCOW_SEED}" =~ ^[0-9a-f]{64}$ ]] || { echo "Invalid mailcow service seed" >&2; return 1; }
export APP_MAILCOW_SEED
_mailcow_secret() {
  printf '%s/%s' "${APP_MAILCOW_SEED}" "$1" | sha256sum | cut -d' ' -f1
}
export APP_MAILCOW_DBROOT="$(_mailcow_secret db-root)"
export APP_MAILCOW_DBPASS="$(_mailcow_secret db-user)"
export APP_MAILCOW_REDISPASS="$(_mailcow_secret redis)"
_mailcow_sogo_key="$(_mailcow_secret sogo)"
export APP_MAILCOW_SOGOKEY="${_mailcow_sogo_key:0:16}"
_mailcow_mdns=$(busctl --timeout=2s call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([A-Za-z0-9.-]*\)"$/\1/p' || true)
export APP_MAILCOW_HOST="${_mailcow_mdns:-${DEVICE_DOMAIN_NAME:-umbrel.local}}"
unset _mailcow_seed_file _mailcow_sogo_key _mailcow_mdns
unset -f _mailcow_secret
export APP_MAILCOW_RUNTIME="${EXPORTS_APP_DATA_DIR:-${EXPORTS_APP_DIR}/data}/releases/ready-${APP_MAILCOW_REVISION}"
# Preserve Nginx request variables when Umbrel expands the HTTP-01 template.
export APP_MAILCOW_DOLLAR='$'

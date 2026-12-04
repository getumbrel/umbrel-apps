# Executor only accepts browser sign-ins from origins it trusts. Umbrel can be
# opened by hostname or IP, over http or https, so trust this device's names.
export APP_EXECUTOR_TRUSTED_ORIGINS="$(
  local_ips=$(hostname --all-ip-addresses 2>/dev/null) || local_ips=""
  for host in "${DEVICE_DOMAIN_NAME}" "${DEVICE_HOSTNAME}" $local_ips; do
    case "$host" in
      ""|*[!a-zA-Z0-9.:-]*) continue ;;
      *:*) host="[$host]" ;;
    esac
    printf 'http://%s:4788,https://%s:4788,' "$host" "$host"
  done | sed 's/,$//'
)"

# Kata rejects any request whose Host header it was not told about. The web
# origin (https://<device>.local:7777) is set in docker-compose.yml; these are
# the other names and addresses of this device, so the kata CLI and other API
# clients can connect by hostname or IP. An entry Kata cannot parse stops the
# daemon, so anything that is not a plain hostname or IP address is skipped.
export APP_KATA_ALLOWED_HOSTS="$(
  local_ips=$(hostname --all-ip-addresses 2>/dev/null) || local_ips=""
  for host in "${DEVICE_HOSTNAME:-}" $local_ips; do
    case "$host" in
      ""|*[!a-zA-Z0-9.:-]*) continue ;;
      *:*) host="[$host]" ;;
    esac
    printf '%s:7777,' "$host"
  done | sed 's/,$//'
)"

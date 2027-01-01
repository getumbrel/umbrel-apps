export APP_TUBEARCHIVIST_PORT="8079"

local_ips=$(hostname --all-ip-addresses 2> /dev/null) || local_ips=""

# Build space-separated http:// and https:// origins with the app_proxy port for TA_HOST.
# Skip IPv6 because Tube Archivist's TA_HOST parser drops the required brackets.
ips_with_port=$(for ip in $local_ips; do
  if [[ "$ip" != *:* ]]; then
    echo -n "http://$ip:$APP_TUBEARCHIVIST_PORT https://$ip:$APP_TUBEARCHIVIST_PORT "
  fi
done | sed 's/ $//')

export APP_TUBEARCHIVIST_LOCAL_URLS="${ips_with_port}"

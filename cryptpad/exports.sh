# Use the mDNS name actually advertised by Avahi, including collision suffixes.
_cryptpad_mdns=$(busctl call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([A-Za-z0-9.-]*\)"$/\1/p' || true)
export APP_CRYPTPAD_HOST="${_cryptpad_mdns:-$DEVICE_DOMAIN_NAME}"
# This asks the kernel for its preferred LAN address without sending a packet.
_cryptpad_ip=$(ip -j -4 route get 192.0.2.1 2>/dev/null | jq -r '.[0] | .prefsrc // .src // empty' || true)
if [[ -z "$_cryptpad_ip" ]]; then
  _cryptpad_ip=$(ip -j -4 addr show up scope global 2>/dev/null | jq -r '[.[] | select(.ifname | test("^(docker|br-|veth|tun|tailscale)") | not) | .addr_info[].local][0] // empty' || true)
fi
export APP_CRYPTPAD_SANDBOX_HOST="${_cryptpad_ip:-$DEVICE_HOSTNAME}"
unset _cryptpad_mdns _cryptpad_ip

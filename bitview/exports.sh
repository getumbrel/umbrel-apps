# The official Bitcoin Node resolves its own storage volume before this export.
# Only mount the selected chain's block files, never wallets or bitcoin.conf.
case "${APP_BITCOIN_NETWORK:-}" in
  mainnet)  export APP_BITVIEW_BLOCKS="${APP_BITCOIN_DATA_DIR}/blocks" ;;
  testnet)  export APP_BITVIEW_BLOCKS="${APP_BITCOIN_DATA_DIR}/testnet3/blocks" ;;
  testnet4|signet|regtest)
    export APP_BITVIEW_BLOCKS="${APP_BITCOIN_DATA_DIR}/${APP_BITCOIN_NETWORK}/blocks" ;;
  *) unset APP_BITVIEW_BLOCKS ;;
esac
# Do not let Docker create a root-owned blocks directory on a new Bitcoin install.
if [[ -n "${APP_BITVIEW_BLOCKS:-}" && ! -d "$APP_BITVIEW_BLOCKS" ]]; then
  export APP_BITVIEW_BLOCKS="${EXPORTS_APP_DIR}/empty"
fi
_bitview_host=$(busctl --timeout=2s call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([a-zA-Z0-9.-]*\)"$/\1/p' || true)
export APP_BITVIEW_HOST="${_bitview_host:-${DEVICE_DOMAIN_NAME}}"
unset _bitview_host

#!/usr/bin/env bash

# Optional LND availability, not permission to connect.
export BOLT12_PAY_LND_REST_URL=""
export BOLT12_PAY_LND_GRPC_ADDRESS=""
export BOLT12_PAY_STATIC_LND_MOUNT="false"
export BOLT12_PAY_LND_MOUNT="${EXPORTS_APP_DIR:?}/data/lnd-unavailable"
export BOLT12_PAY_BITCOIN_NETWORK="mainnet"

bolt12_bitcoin_settings="${UMBREL_ROOT}/app-data/bitcoin/data/app/settings.json"

if [ -f "$bolt12_bitcoin_settings" ]; then
    bolt12_chain="$(jq -r '.chain // "main"' "$bolt12_bitcoin_settings")"
    case "$bolt12_chain" in
        main) export BOLT12_PAY_BITCOIN_NETWORK="mainnet" ;;
        test) export BOLT12_PAY_BITCOIN_NETWORK="testnet" ;;
        testnet4|signet|regtest)
            export BOLT12_PAY_BITCOIN_NETWORK="$bolt12_chain" ;;
    esac
fi

bolt12_lightning_dir="${UMBREL_ROOT}/app-data/lightning"
bolt12_lnd_dir="${bolt12_lightning_dir}/data/lnd"

if [ -f "$bolt12_lightning_dir/umbrel-app.yml" ] &&
   [ -d "$bolt12_lnd_dir" ]; then
    export BOLT12_PAY_LND_MOUNT="$bolt12_lnd_dir"
    export BOLT12_PAY_LND_REST_URL="https://lightning_lnd_1:8080"
    export BOLT12_PAY_LND_GRPC_ADDRESS="https://lightning_lnd_1:10009"
    export BOLT12_PAY_STATIC_LND_MOUNT="true"
fi

unset bolt12_bitcoin_settings bolt12_chain
unset bolt12_lightning_dir bolt12_lnd_dir

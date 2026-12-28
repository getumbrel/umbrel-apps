#!/bin/sh
set -eu
# Service settings are injected by umbrelOS after Compose interpolation.
WA_PUBLIC_URL=${WA_PUBLIC_URL%/}
case "$WA_PUBLIC_URL" in
    https://*) ;;
    *) echo 'WA_PUBLIC_URL must be an HTTPS origin.' >&2; exit 1 ;;
esac
authority=${WA_PUBLIC_URL#https://}
if ! printf '%s\n' "$authority" | grep -Eq '^([A-Za-z0-9.-]+|\[[0-9A-Fa-f:]+\])(:[0-9]+)?$' || [ "$(printf '%s' "$authority" | wc -l)" -ne 0 ]; then
    echo 'WA_PUBLIC_URL must contain only a hostname or IP address and an optional port.' >&2
    exit 1
fi
export WA_PUBLIC_URL
case "$1" in
    gateway)
        sed -e "s|@ORIGIN@|$WA_PUBLIC_URL|g" -e "s|@AUTHORITY@|$authority|g" /opt/umbrel/nginx.conf > /tmp/wa-nginx.conf
        exec nginx -c /tmp/wa-nginx.conf -g 'daemon off;'
        ;;
    play)
        export PUSHER_URL="$WA_PUBLIC_URL/"
        export PUBLIC_MAP_STORAGE_URL="$WA_PUBLIC_URL/map-storage"
        exec npm run start
        ;;
    back)
        export PLAY_URL="$WA_PUBLIC_URL" PUBLIC_MAP_STORAGE_URL="$WA_PUBLIC_URL/map-storage"
        export LIVEKIT_HOST="$WA_PUBLIC_URL"
        exec node --import tsx --import /opt/umbrel/local-maps.mjs src/server.ts
        ;;
    map-storage)
        export DIRECT_UPLOAD_URL="$WA_PUBLIC_URL/map-storage/upload"
        export PUSHER_URL="$WA_PUBLIC_URL"
        export ENTITY_COLLECTION_URLS="$WA_PUBLIC_URL/collections/FurnitureCollection.json,$WA_PUBLIC_URL/collections/OfficeCollection.json"
        node /opt/umbrel/seed-maps.cjs
        exec npm run start
        ;;
esac
exit 1

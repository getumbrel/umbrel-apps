# Independently derive database, API and service secrets from the Umbrel seed.
_supabase_entropy() {
  derive_entropy "app-${EXPORTS_APP_ID}-seed-$1"
}

_supabase_b64() {
  openssl base64 -A | tr '+/' '-_' | tr -d '='
}

_supabase_jwt() {
  # Stable issuance/expiry, independent of the time this file is sourced.
  local header payload signature
  header=$(printf '%s' '{"alg":"HS256","typ":"JWT"}' | _supabase_b64)
  payload=$(printf '{"role":"%s","iss":"supabase","iat":1793404800,"exp":2114380800}' "$1" | _supabase_b64)
  signature=$(printf '%s.%s' "$header" "$payload" | openssl dgst -sha256 -binary -hmac "$APP_SUPABASE_JWT" | _supabase_b64)
  printf '%s.%s.%s' "$header" "$payload" "$signature"
}

_supabase_key() {
  local prefix checksum
  prefix="sb_${1}_$( _supabase_entropy "api-$1" | openssl dgst -sha256 -binary | _supabase_b64 | cut -c1-22 )"
  checksum=$(printf 'supabase-self-hosted|%s' "$prefix" | openssl dgst -sha256 -binary | _supabase_b64 | cut -c1-8)
  printf '%s_%s' "$prefix" "$checksum"
}

# Honor the actual mDNS name when Avahi resolved a hostname conflict.
_supabase_domain=$(busctl --timeout=2s call org.freedesktop.Avahi / org.freedesktop.Avahi.Server GetHostNameFqdn 2>/dev/null | sed -n 's/^s "\([A-Za-z0-9.-]*\)"$/\1/p' || true)
export APP_SUPABASE_DOMAIN="${_supabase_domain:-${DEVICE_DOMAIN_NAME:-umbrel.local}}"

APP_SUPABASE_DB=$(_supabase_entropy database)
APP_SUPABASE_JWT=$(_supabase_entropy jwt)
APP_SUPABASE_ANON=$(_supabase_jwt anon)
APP_SUPABASE_SERVICE=$(_supabase_jwt service_role)
APP_SUPABASE_PUBLISHABLE=$(_supabase_key publishable)
APP_SUPABASE_SECRET=$(_supabase_key secret)
APP_SUPABASE_META=$(_supabase_entropy meta)
APP_SUPABASE_REALTIME=$(_supabase_entropy realtime)
APP_SUPABASE_CIPHER=$(_supabase_entropy realtime-cipher | cut -c1-16)
APP_SUPABASE_POOL=$(_supabase_entropy pool)
APP_SUPABASE_VAULT=$(_supabase_entropy pool-vault | cut -c1-32)
APP_SUPABASE_S3_ID=$(_supabase_entropy s3-id | cut -c1-32)
APP_SUPABASE_S3_KEY=$(_supabase_entropy s3-key)
export APP_SUPABASE_DB APP_SUPABASE_JWT APP_SUPABASE_ANON APP_SUPABASE_SERVICE
export APP_SUPABASE_PUBLISHABLE APP_SUPABASE_SECRET APP_SUPABASE_META
export APP_SUPABASE_REALTIME APP_SUPABASE_CIPHER APP_SUPABASE_POOL APP_SUPABASE_VAULT
export APP_SUPABASE_S3_ID APP_SUPABASE_S3_KEY
unset _supabase_domain
unset -f _supabase_entropy _supabase_b64 _supabase_jwt _supabase_key

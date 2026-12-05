// Upgrade a local bookmark before the sign-in form or calendar runs. Tor uses its own transport.
if (location.protocol === 'http:' && !location.hostname.endsWith('.onion')) {
  const secure = new URL(location.href)
  secure.protocol = 'https:'
  location.replace(secure.href)
}

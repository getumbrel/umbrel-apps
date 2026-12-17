'use strict'

// The dashboard's Next.js login action calls the API over plain loopback
// without forwarding the HTTPS scheme. Both dashboard entry points require
// TLS. Restore that scheme only for these in-container authentication calls
// so Pangolin sets Secure on the browser session as it does on API login.
const {subscribe} = require('node:diagnostics_channel')
const loopback = new Set(['127.0.0.1', '::1', '::ffff:127.0.0.1'])
subscribe('http.server.request.start', ({request}) => {
  if (request.socket?.localPort !== 3000 || !loopback.has(request.socket.remoteAddress)) return
  if (request.url?.startsWith('/api/v1/auth/') && !request.headers['x-forwarded-proto']) {
    request.headers['x-forwarded-proto'] = 'https'
  }
})

// Start the same three processes as the upstream image with a same-origin API for LAN browsers.
const url = require('./origin.cjs')

const api = url.origin + '/api'
const common = {
  ...process.env,
  MAIN_URL: url.origin,
  FRONTEND_URL: url.origin,
  NEXT_PUBLIC_BACKEND_URL: api,
  BACKEND_URL: process.env.BACKEND_INTERNAL_URL,
  NOT_SECURED: url.protocol === 'http:' ? 'true' : '',
  DISABLE_REGISTRATION: process.env.DISABLE_REGISTRATION || 'true',
}

module.exports = {
  apps: ['backend', 'orchestrator', 'frontend'].map(name => ({
    name,
    cwd: '/app/apps/' + name,
    script: 'pnpm',
    args: 'start',
    interpreter: 'none',
    env: name === 'frontend'
      ? { ...common, NEXT_PUBLIC_BACKEND_URL: '/api' }
      : common,
  })),
}

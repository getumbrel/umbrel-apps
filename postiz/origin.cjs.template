const {existsSync} = require('node:fs')

if (existsSync('/config/postiz.env')) process.loadEnvFile('/config/postiz.env')
const url = new URL(process.env.POSTIZ_PUBLIC_URL || process.env.POSTIZ_LAN_URL)
if (!['http:', 'https:'].includes(url.protocol) || url.username || url.password ||
    url.pathname !== '/' || url.search || url.hash) {
  throw new Error('POSTIZ_PUBLIC_URL must be an HTTP or HTTPS origin, such as https://postiz.example.com')
}
module.exports = url

# CryptPad on Umbrel

Open the CryptPad tile to create a document or sign in. The workspace and the editor use two separate HTTPS origins. On a typical home network these are `https://umbrel.local:3790` and your Umbrel’s LAN IPv4 address on port `3790`.

## Local access

On each device, open the Umbrel dashboard and go to **Settings → Advanced settings → Network → HTTPS access**. Choose **How to use HTTPS → Advanced certificate settings** and follow the instructions for that device. Restart the browser and open the CryptPad tile. Both addresses must be reachable by anyone opening a shared document. If the Umbrel’s LAN IP changes, restart CryptPad. [Umbrel HTTPS instructions](https://umbrel.com/support/basics/accessing-your-umbrel-over-https)

You can start writing as a guest. To set up the first administrator, open CryptPad’s **app settings → Advanced → Logs** in Umbrel and select the `cryptpad` service. Open the private `/install/#…` link it printed. The setup wizard lets you create the administrator and configure registration. Keep the link private.

If an editor frame fails to open, visit `/api/config` on the sandbox address to check connectivity and certificate trust. Open `/checkup/` on the main address for CryptPad’s connection tests. On the local gateway, each tab connects directly to the drive using CryptPad’s built-in in-page store.

## Custom domains and Office editors

Set `CRYPTPAD_MAIN_URL` and `CRYPTPAD_SANDBOX_URL` in the app’s environment settings to HTTPS addresses on two different hostnames. Configure DNS and certificates for both. Forward both domains at the root path with WebSocket support. A proxy on the Umbrel Docker network can use `http://cryptpad_cryptpad_1:3000`. A proxy on the LAN can use `http://<umbrel-lan-ip>:3790`. Open the configured main address and keep it stable for shared links. [CryptPad installation guide](https://docs.cryptpad.org/en/admin_guide/installation.html)

Rich text, code, forms, Kanban and whiteboards are available on a fresh install. To add the optional Office document, spreadsheet and presentation editors, review the licenses and set `CPAD_INSTALL_OFFICE=yes`. The first download takes several minutes and requires several gigabytes. Subsequent starts reuse the installed editor files. [Upstream Office integration and license information](https://github.com/cryptpad/cryptpad/tree/2026.10.2/www/common/onlyoffice)

## Backups

Back up the complete CryptPad data folder. It holds encrypted documents, uploads, login blocks, server state, the instance’s login salt and optional Office editor files. Restore these together so existing accounts and document links continue to work. The default location is `app-data/cryptpad/data`.

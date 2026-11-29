---
name: umbrel-test-community-store
description: Use when installing and verifying a community app-store repository (your own fork or a test store) on a real umbrelOS device before App Store submission, including adding the community store, installing the app, verifying host ports, and browser-driven UI checks.
---

# Umbrel Test Community Store

Install and end-to-end test a community app-store repository on a real umbrelOS device — the "does my port work?" check before opening an App Store PR.

For the authoritative testing standard and package changes found during testing, use `umbrel-test-app` and `umbrel-package-app`. This skill covers the community-store route only; the official-source rsync route lives in `umbrel-test-app`.

## When to use

- The user has an umbrel-app-store repo (their own fork, a test store) and wants it installed on their real Umbrel.
- The goal is proof that the package genuinely installs and its ports work before committing to the official store.

## Preflight

- Read the repo: `umbrel-app-store.yml` (store `id`, app ids must start with the store-id prefix) and the app directory's `umbrel-app.yml` — the `port` field is the app's host port.
- Read the app's `docker-compose.yml` — note every published host port (TCP ranges and UDP). A port range (e.g. 25500-25600) that starts successfully proves no host conflict; the app only binds those ports later, per its own configuration (e.g. when the user creates a server in the app).
- Confirm umbrelOS version and that you can reach the device UI.

## The flow (proven)

1. **Add the store.** Umbrel UI → App Store → top-right "…" button → **Community App Stores**. The dropdown lists `Manage` plus already-added store names. If the store is already listed (the user often adds it themselves), click it; otherwise `Manage` → add the repo URL (`https://github.com/<user>/<repo>`).
2. **Install.** Open the store page and click **Install** on the app card. The install starts immediately (progress pill "Installing… N%"); no detail page is required. Do not interrupt while images pull — progress stalls around 89% for a long time.
3. **Wait for ready.** Poll app state until the device reports the app ready. Via the umbrel MCP tools, use `get_app_status`/`list_apps`; on a device with SSH, `sudo umbreld client apps.state.query --appId "$APP_ID"`.
4. **Verify the app URL.** On umbrelOS 2.x the app is served on the manifest's host port: open `http://<device-ip>:<manifest-port>/`. The app's own UI (login page, setup page, status page) loading proves the whole `app_proxy` → sidecar chain works. Also open it over `https://` on the same port (self-signed cert: one-time "Advanced → Proceed"). The `/app/<app-id>/` path style is not used on 2.x (404); opening a home-screen tile lands on the port URL in a new tab.
5. **Verify published ports.** From another host on the LAN, for each declared TCP port:

   ```sh
   # Example: app manifest port 8444, published range 25500-25600 (expand your own)
   for p in 8444 25500 25565 25600; do
     timeout 3 bash -c "echo > /dev/tcp/<device-ip>/$p" && echo "$p open" || echo "$p closed"
   done
   ```

   TCP-open on Docker's userland proxy proves the publish, not that the app listens; the real proof is the app actually binding the port (e.g. creating a server in the app). UDP ports have no handshake — treat a send as inconclusive.
6. **Verify credentials/onboarding** as in `umbrel-test-app` (default credentials, deterministic password behavior, real workflow, restart, persistence, logs).

## Driving the Umbrel UI from an agent browser

The umbrel SPA hides controls behind shadow DOM, so `document.querySelectorAll('button')` misses them.

- Find menu items through the accessibility tree, then click by geometry:

  ```python
  tree = cdp('Accessibility.getFullAXTree')['nodes']
  # find node by name (e.g. menuitem "Community App Stores"), then:
  box = cdp('DOM.getBoxModel', backendNodeId=n)['model']['content']
  x = (box[0]+box[2]+box[4]+box[6])/4; y = (box[1]+box[3]+box[5]+box[7])/4
  click_at_xy(x, y)
  ```

- Reach the device at its host gateway (e.g. `http://10.21.0.1/` from an app sandbox). `umbrel.local` may not resolve everywhere.
- **http and https are separate origins**: the login session cookie from the http origin does not carry to https. Stay on one origin for UI work.
- Login is a single password field. Saved logins: fill via the vault (a masked fill flow), never echo passwords.
- Screenshots + vision analysis are the dependable way to read SPA state; `body.innerText` is often empty even when the page renders.
- Driver pitfalls: the tab can drift to `about:blank` — recover with `ensure_real_tab()` and re-navigate; never use long JS promises in `js()` (daemon response timeout ~5s) — sleep in host-language code instead; retry once on driver hiccups, and if a human takes over the mouse, end the turn and ask them to hand back.
- The umbrel MCP server may expose read-only tools (list/status only). Installs then go through the UI.

## Evidence

Record what was proved, per the `umbrel-test-app` Evidence section: app id/version, device + umbrelOS version, architecture, community store URL, install source, browser route(s) opened, ports verified, functionality tested, restart/persistence results, and untested paths. Do not commit or paste secrets, tokens, cookies, app-proxy credentials, or user data.
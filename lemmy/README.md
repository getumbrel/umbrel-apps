# Lemmy on Umbrel

A community forum for sharing links and following discussions across the fediverse

Open Lemmy from the dashboard, choose the permanent address for your instance and confirm with the Lemmy password under **App settings → Default credentials**. The first start prepares PostgreSQL and creates the **admin** account. Sign in with the same password. You can change it in Lemmy afterwards. Registration starts closed.

## Choose an address

- **Home network.** Lemmy uses your Umbrel’s local HTTPS hostname and port 8536, for example `https://umbrel.local:8536`. Trust the Umbrel local certificate on your devices. You can create communities, post and share images on your LAN. Federation starts disabled and the outgoing federation worker stays off in this mode.
- **Public instance.** Choose the final DNS hostname, such as `forum.example.org`, during first launch. Accounts, communities and posts keep this hostname for their lifetime. Configure DNS and terminate public HTTPS on port 443. Forward all paths to the Umbrel HTTPS app endpoint on port 8536, including `/.well-known/`, `/inbox`, `/api/` and `/pictrs/`. Connect to the origin using the hostname on the Umbrel certificate and trust its CA. Preserve the public HTTP `Host`, `Accept` and signed request headers end to end. The domain should also resolve from your LAN. The dashboard shortcut opens the selected address.

The first choice is stored with the database and survives restarts and upgrades. To use a different permanent address, create a fresh instance. Public posts are readable by anyone who can reach the instance. Use Lemmy’s administration settings to open registration or review applications.

## Email

For password resets, notifications and email verification, set the SMTP server (with port) and sender address together under **App settings → Advanced settings**. Add the SMTP username and password when required. Use `starttls` for submission on port 587 or `tls` for implicit TLS on port 465. Save the settings and verify delivery before requiring email verification.

## Backups

Use Umbrel backups for the entire app. PostgreSQL holds accounts, discussions and signing keys. The media directory holds the pict-rs database, uploads and thumbnails. The instance directory records the permanent hostname and initial setup state. Restore them together with the original Umbrel secrets and address.

[Upstream installation and reverse-proxy guide](https://join-lemmy.org/docs/administration/install_docker.html)

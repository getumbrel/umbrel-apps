# mailcow on Umbrel

A mail server for your domains with webmail and shared calendars

This package runs mailcow: dockerized **2026-11b** on 64-bit Intel/AMD and ARM Umbrels. It includes the upstream admin panel, SOGo webmail and groupware, Postfix, Dovecot, Rspamd and ClamAV.

## First sign-in

Open **mailcow** from the Umbrel dashboard, sign in to Umbrel if prompted, then sign in to mailcow as **admin** with the password in the app details. The first start downloads the pinned mailcow source and container images and initializes the database and filters. Trust your Umbrel's local HTTPS certificate when prompted. On a device named umbrel, the admin link is `https://umbrel.local:12480/admin/`. The mailbox login and SOGo webmail are at `/` and `/SOGo/` on the same origin.

Allow at least **6 GiB RAM, 1 GiB swap and 20 GiB disk** for mailcow, plus room for mail and your other apps. Public delivery and filtering require outbound DNS (UDP and TCP 53). Local startup checks the resolver directly. Upstream's separate Internet check also uses ICMP, so blocked pings can appear in the Unbound logs. The package uses IPv4. Inside the private engine, the mail services use the `172.30.94.0/24` subnet and the `br-mailcow` bridge. The official and community packages use the same host ports and keep separate app data.

## Docker access

Umbrel starts a dedicated Docker engine and a Compose controller. Only the controller and mailcow’s two upstream management services use the private engine socket. The engine has its own network namespace, listens on a Unix socket and does not publish a Docker API port. The engine container requires privileged mode to run nested containers and set up their networking. It shares the Umbrel kernel. Its persistent mounts are scoped to this app.

The engine uses `fuse-overlayfs` to share image layers on disk and applies umbrelOS log rotation to its containers. It uses the FUSE-capable Docker image in rootful mode to preserve incoming SMTP client addresses. The mailcow API manages the inner services, Ofelia runs their scheduled tasks, and mailcow’s firewall operates on the inner bridge. The controller applies hostname and scanning settings when Umbrel restarts the app. It stops the inner services before the engine shuts down.

## Connect a public mail domain

1. Choose a hostname such as `mail.example.org`. Open the app settings on Umbrel, set **MAILCOW_HOSTNAME** to that DNS name and save. Use an ordinary DNS-only A record targeting your public IPv4 address. Leave out AAAA records for this IPv4 package. Ask your IP provider to set PTR to the same hostname. Direct Internet mail requires a reachable public address and inbound and outbound TCP 25.
2. Forward the public ports below to your Umbrel's LAN IPv4 address. Public 80 serves the certificate challenge and redirects other requests to HTTPS. Public 443 goes directly to mailcow with its own certificate. Keep the Umbrel dashboard port 12480 on your LAN.
3. Once DNS and the TCP 80 forward work, set **SKIP_LETS_ENCRYPT** to **n** and save. The ACME service requests and renews the certificate for the configured mail hostname. Check the certificate at `https://mail.example.org` and in a TLS mail client. Until issuance, the mail protocols present a unique local certificate. Use the same mail hostname for IMAP and SMTP.
4. Sign in under `/admin/` and open **E-Mail → Configuration**. When creating the domain, choose **Add domain and restart SOGo** so webmail picks it up, then add a mailbox. Publish your MX pointing to the mail hostname, the DKIM public key from mailcow, and your SPF and DMARC records. Switch an existing domain's MX when the new mailbox is ready. Autodiscover and other additional hostnames need matching DNS and certificate coverage if you choose to use them.

| Service | Public TCP | Umbrel TCP |
| --- | ---: | ---: |
| SMTP between servers | 25 | 12025 |
| HTTP / ACME HTTP-01 | 80 | 12481 |
| HTTPS / webmail / CalDAV / CardDAV | 443 | 12443 |
| Submission (implicit TLS) | 465 | 12465 |
| Submission (STARTTLS) | 587 | 12587 |
| IMAP (implicit TLS) | 993 | 12993 |
| IMAP (STARTTLS, optional) | 143 | 12143 |
| POP3 (implicit TLS, optional) | 995 | 12995 |
| POP3 (STARTTLS, optional) | 110 | 12110 |
| ManageSieve (optional) | 4190 | 16190 |

For modern clients, use IMAP 993 and submission 465 or 587 on the public hostname. Forward the optional protocols only when your clients use them. A local mail client that connects directly to the LAN address uses the ports in the last column. Each public IP and port can forward to one mail server.

## Updates and backups

Use the Umbrel App Store to update mailcow. This package tracks upstream **2026-11b**. Image digests and the exact upstream Git revision are pinned together. Restarts reuse the local release. When a new release is prepared, local changes to the runtime configuration are merged into a separate checkout. A conflicting merge stops the new release and keeps the previous checkout for recovery.

For a consistent full backup, stop mailcow in Umbrel and back up the entire `app-data/mailcow/data/` directory, preserving permissions and ownership. It includes the service seed, TLS material, configuration, SQL and Redis data, queued messages, mailboxes and encryption keys. Restore this directory together while the app is stopped. The `data/engine/` directory holds disposable Docker images, container metadata and generated resources. Umbrel excludes it from backups. A restore can recreate this directory from the pinned images and the app data. On a replacement Umbrel, use the administrator password from the backed-up installation. Restore using the same package version before applying an update.

[mailcow source and license](https://github.com/mailcow/mailcow-dockerized/tree/2026-11b) · [System requirements](https://docs.mailcow.email/getstarted/prerequisite-system/) · [DNS setup](https://docs.mailcow.email/getstarted/prerequisite-dns/) · [Client settings](https://docs.mailcow.email/client/client-manual/)

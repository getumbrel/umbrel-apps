# Notesnook on Umbrel

An encrypted notebook that syncs across your devices

Open Notesnook from your Umbrel dashboard, trust the local HTTPS certificate and create your Notesnook account. The editor connects to the sync, identity, event and attachment services on this Umbrel. Save your account recovery key from Settings → Profile. Notes you make before creating an account are local to that browser until you sign in and sync.

MongoDB 7 requires AVX on x86-64 or ARMv8.2-A or later on ARM. For Raspberry Pi installations, use a Pi 5. [MongoDB hardware requirements](https://www.mongodb.com/docs/v7.0/administration/production-notes/)

**Before your first logout**, set up an authenticator in **Settings → Authentication → Change 2FA method** and save the recovery codes, or configure SMTP in Umbrel. Notesnook 3.4.14 asks for an email code by default when you sign in on a new device.

## Connect another device

Before signing in on the Notesnook desktop or mobile app, open **Settings → Customization → Servers**. Open `/umbrel-servers.txt` on your Notesnook web address to copy the four addresses for your own Umbrel. The table shows an example. Select **Test connection**, save, let the app restart, then sign in with the account you created on Umbrel. Trust the same Umbrel certificate authority on that device.

| Server | Example for a device at `umbrel.local` and `192.168.1.50` |
| --- | --- |
| Sync | `https://umbrel.local:8864/sync` |
| Authentication | `https://umbrel.local:8864/auth` |
| Events (SSE) | `https://umbrel.local:8864/events` |
| Monograph | `https://192.168.1.50:8864` |

Monograph serves published notes on your Umbrel's LAN IP, on a separate browser origin from the editor. Anyone who can reach that address can open a published link, subject to the password or other sharing options you choose. Keeping your Umbrel at a stable LAN IP keeps those links valid.

## Accounts and backups

Set `DISABLE_SIGNUPS` to `true` in the Umbrel app settings after everyone has registered. To receive password-reset links or use email two-factor authentication, set `SMTP_HOST`, `SMTP_PORT`, `SMTP_USERNAME` and `SMTP_PASSWORD`. For two-factor authentication without a mail server, use an authenticator app and keep its recovery codes.

Umbrel app-data backups include the database, attachment store and signing keys. For a portable copy of your own notes, use Notesnook's backup or export settings. Keep the recovery key and the password for encrypted backups somewhere you can access if you lose this device.

[Notesnook source](https://github.com/streetwriters/notesnook) · [Sync server and self-hosting instructions](https://github.com/streetwriters/notesnook-sync-server#using-docker) · [Web container](https://hub.docker.com/r/heyfworld/notesnook-web)

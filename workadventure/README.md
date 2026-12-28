# WorkAdventure on Umbrel

A virtual office where walking up to someone starts a conversation

Install the app, trust your Umbrel's local HTTPS certificate on each device, and open WorkAdventure from the dashboard. Choose a name and avatar, allow the camera and microphone if you want to use them, and walk up to another participant. Use the room's invitation link to meet in the same office. Anyone with network access to the office can join as a guest.

## Maps

The office and conference room are installed locally on first launch. To upload a world, open `/map-storage/` on the same HTTPS address and use `admin` with the app password shown by Umbrel. Open an uploaded world at `/~/path/to/map.wam`. Enable **MAP_EDITOR_ALLOW_ALL_USERS** in the app settings to allow everyone in your trusted group to edit maps in their browser. [Starter map and artwork credits](https://github.com/workadventure/map-starter-kit/tree/1143646a9c02c3928eac4acbb123642c62a48a85)

## Invite people outside your LAN

1. Route a public HTTPS hostname to the Umbrel app on port `4785`. Forward the complete site, including WebSocket upgrades. Set **WA_PUBLIC_URL** in the app settings to the public origin, for example `https://office.example.com`. Browsers and the app containers must be able to reach it. Protect a private office with a VPN or configure WorkAdventure's OpenID Connect login before making it public.
2. For larger conversations, forward TCP `4786` and UDP `4787` directly to the same ports on your Umbrel. Set **NODE_IP** to the IPv4 address guests can reach. A web tunnel alone does not carry these media connections. On the LAN the app discovers the local address automatically.
3. Small groups use peer-to-peer media. For peers behind restrictive NATs or firewalls, configure your TURN service in **TURN_SERVER** and **TURN_STATIC_AUTH_SECRET**. **STUN_SERVER** can also be set. Test audio in both directions from the networks you intend to use.

Proximity chat works for guests. For persistent messages and offline contacts, connect a separate Synapse server and configure the same OpenID Connect provider on both sides. The upstream guide lists the relevant settings for the `play` service. [Matrix integration](https://github.com/workadventure/workadventure/blob/v1.35.2/docs/others/self-hosting/matrix.md) · [OpenID Connect](https://github.com/workadventure/workadventure/blob/v1.35.2/docs/others/self-hosting/openid.md)

## Backup

Stop the app before manually copying its entire `data/` directory. It contains uploaded maps, local edits and Redis state. Keep the Umbrel recovery information with your backup so installation-specific credentials can be restored.

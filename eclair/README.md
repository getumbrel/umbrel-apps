# Eclair on Umbrel

A community dashboard and packaging for ACINQ Eclair 0.14.9, commit `685cea5`, on umbrelOS 2.x. This package is independent of LND and Core Lightning. It does not import their wallets or channels. The automated installation and payment tests use disposable regtest wallets with valueless coins. Mainnet is an explicit opt-in. The dashboard and packaging have no independent security audit.

The official package uses the ID `eclair` and creates its own node. The community package and this package have independent data directories, credentials, wallets and peer ports. Installation does not migrate a node. Never copy a live channel database between installations.

## First launch

Start **Bitcoin Node** on umbrelOS 2.x and select **Bitcoin Core 32.1**. The first launch downloads the official Eclair archive (about 107 MiB) into the app cache. The launcher checks its SHA-256 against the digest from the signed ACINQ release every time it runs. The JDK and dashboard images are pinned by multi-platform manifest digest. The JVM heap defaults to 1 GiB. Allow additional memory for native code, temporary files and your Bitcoin node.

Open Eclair from the Umbrel desktop. **Check only** is the default. This mode checks the backend and writes local status information. It does not create node keys, change Bitcoin settings, create a wallet or run a Lightning peer. Keep the system on this setting when only checking compatibility. Inspect the results under **Setup & backups**.

The backend must offer a current Bitcoin Core 32.x release, an unpruned and synchronized blockchain, the synchronized transaction index, wallet RPC, and the raw transaction and block hash ZeroMQ publishers. Eclair 0.14.9 requires at least Core 32. A previously pruned backend may need to download the whole chain again. Do not reconfigure a production node for this test.

## Activate your node

1. For testing, use a separate Bitcoin Node set to regtest with txindex enabled. Keep production installations on their original network.
2. In Umbrel, open the settings for Eclair. Set `ECLAIR_NETWORK` to the exact network used by the connected backend and apply. Choose `regtest` for the disposable test. Only select `mainnet` if you intend to run a real node. Signet, testnet4 and mainnet are outside the automated test scope. Wait for the Online indicator.
3. On the first enabled run the app creates a fresh Eclair identity, separate channel keys and a BIP39 signer using ACINQ’s library and Java SecureRandom. It creates a dedicated Bitcoin Core wallet named `eclair-<network>` with private keys disabled and imports four public receive/change descriptors derived by the Eclair signer. The wallet is loaded on future Core starts. No coins are sent. The package checks descriptor and key identity before each start.
4. Adding a wallet may affect other clients which use Bitcoin Core without a wallet name. Configure those clients to select their own wallet explicitly. The wallet is stored in Bitcoin Node and can remain there after Eclair is uninstalled. This package never deletes or repurposes an existing wallet.
5. Verify the watch-only wallet under **Setup**. Read the recovery section below before funding. Use **Channels → Fund wallet** to display the on-chain address for the selected network. Verify it before use. You need confirmed on-chain funds to open a channel and inbound liquidity to receive a Lightning payment.

## Dashboard

- **Overview** reports the sendable and receivable amounts on enabled channels with connected peers. Actual routes, reserves, fees and channel limits affect how much you can transfer. Balances refresh every ten seconds.
- **Payments** accepts BOLT11 invoices. Leave the amount empty for a fixed invoice. Enter whole satoshis for an amountless invoice. Set the maximum routing fee in satoshis and check the exact amount, total, recipient key, expiry and payment hash. The dashboard refuses expired, wrong-network, self, pending and previously paid invoices. If the result is uncertain, check the hash in Eclair. The dashboard keeps a local guard for ambiguous outcomes. Do not resend blindly.
- To receive, enter the amount and description, choose the expiry and create an invoice. A QR code and copyable invoice appear. Sharing private routing hints discloses peer information to the recipient of the invoice. The history shows up to twenty recent settled transactions. The terminal exposes more detailed information.
- **Channels** accepts a peer URI of the form `publicKey@host:port`. Use a public IPv4 or Tor v3 address, or a local IPv4 peer on regtest. Choose an already connected peer and set capacity in satoshis, the funding rate in sat/vB and the funding fee budget in satoshis. Channels default to private. Public announcements disclose channel information. Wait for enough block confirmations.
- **Edit fees** affects every channel to the same peer. Values are in millisatoshis and parts per million. **Close channel** requests cooperative settlement to your local wallet. The peer must agree. Force closes, wallet withdrawals and key export are excluded from the web interface.
- For each spend, connection or channel change, review the details and enter the Eclair app password from **Default credentials** in Umbrel. This is a confirmation step within your Umbrel account. Anyone with access to that account can retrieve it. Keep Umbrel authentication enabled. Single-use reviews expire within two minutes. Do not share screenshots of your wallet, credentials or invoices.

## Administration

Select the **node** container in the Umbrel terminal, then use the local client. The following commands only read state.

```sh
bash /app/cli getinfo
bash /app/cli peers
bash /app/cli channelbalances
bash /app/cli onchainbalance
```

The client accepts Eclair API names and separate `name=value` arguments. For example, on a disposable regtest node you can create a test invoice with `bash /app/cli createinvoice description=Test amountMsat=1000`. That is one satoshi. The terminal has full node authority including payments. Review units and recipients before using any write operation. Terminal commands bypass dashboard confirmations and limits. Avoid using the CLI and dashboard concurrently for payments.

## Access and boundaries

- Umbrel serves the dashboard on HTTPS port 9744 with Umbrel authentication. The web service uses an internal bridge and a read-only mount for filtered status and a Unix socket. It can submit a fixed set of commands. The node process validates requests, issues single-use reviews and verifies the app password. Only local scripts and styles are loaded. Keep the dashboard private.
- TCP 19737 is reserved for incoming Lightning connections. Docker publishes it on the host. There is no automatic router forwarding, public IP announcement or inbound peer onion address. Do not forward the dashboard or API. No change to LND's or CLN's ports is required.
- The Eclair API listens on loopback inside the node container. Its random token rotates on every start. Outside regtest, the package configures outbound peer connections through Bitcoin Node's Tor SOCKS service. External blockchain watchdog sources are disabled. The distribution download uses HTTPS directly.
- Only the node container receives Bitcoin RPC credentials and the signing directory. Umbrel RPC credentials can give broad authority over the Bitcoin backend, including other wallets. Install only trusted software on the host. A watch-only wallet protects the signer's private keys from being stored in Core. It does not isolate a compromised host or hide wallet activity from other RPC clients.
- No Docker socket, host filesystem root or privileged container is required. The packaging uses UID 1000. Do not change data directories, providers or networks once the node has been initialized.

## Recovery comes before funding

In the node container the private directory is `/state/live`, corresponding to the app's `data/state/live` folder. Preserve the full app state securely. The following items are essential.

| Material | Purpose |
| --- | --- |
| `eclair-signer.conf` | On-chain signing secret and wallet origin |
| `node_seed.dat` and `channel_seed.dat` | Node identity and channel keys |
| `<network>/eclair.sqlite.bak` | Consistent channel snapshot updated by Eclair after changes |
| Matching Bitcoin Core wallet backup | Descriptor wallet and wallet metadata stored in Bitcoin Node |

Keep these encrypted and off the device. Refresh the channel snapshot copy continuously after changes. A snapshot on the same disk is not an independent backup. The time shown by the dashboard only confirms a local snapshot exists. A newly initialized node may not yet have one. The package does not automate off-device backup or recovery.

Umbrel backups exclude the local identity marker, regenerated credentials, cache and status. Missing markers, missing channel state on an initialized node, key mismatches, and unexpected wallets prevent automatic startup. This check cannot prove the freshness of a database, especially after manual file copies. Never start a stale Lightning state or operate two copies of a node. Stop and consult ACINQ's recovery guidance if the state is uncertain. Avoid deleting keys or bypassing the checks. Uninstalling or resetting a funded node can result in loss.

## References

- [Eclair release and verification](https://github.com/ACINQ/eclair/releases/tag/v0.14.9)
- [Bitcoin Core version requirement](https://github.com/ACINQ/eclair/releases/tag/v0.14.8)
- [ACINQ descriptor signer](https://github.com/ACINQ/eclair/blob/v0.14.9/docs/ManagingBitcoinCoreKeys.md)
- [Channel backups](https://github.com/ACINQ/eclair/tree/v0.14.9#backup)
- [Eclair API](https://acinq.github.io/eclair/)
- [Umbrel Bitcoin Node](https://apps.umbrel.com/app/bitcoin)
- [StartOS package used as a comparison](https://github.com/Start9Labs/eclair-startos)

# Security Policy

This policy covers the Namecoin ElectrumX Umbrel app package in this directory:
its manifest, Docker Compose configuration, scripts, and the Umbrel-specific
container images it references.

A vulnerability in ElectrumX itself belongs with its upstream project. Follow
[ElectrumX's security
policy](https://github.com/spesmilo/electrumx/security/policy) as the primary
reporting channel. For a vulnerability specific to Namecoin or Namecoin's
ElectrumX fork, use [Namecoin's coordinated vulnerability disclosure
policy](https://www.namecoin.org/team/security/) as the primary reporting
channel.

## Reporting a vulnerability

For a vulnerability in this Umbrel packaging or its Umbrel-specific images,
use these private backup contacts. Never report a vulnerability in a public
issue, pull request, or discussion:

- Email: [ctim69945@gmail.com](mailto:ctim69945@gmail.com)
- OpenPGP key: [mstrofnone's public key](https://github.com/mstrofnone.gpg)
- OpenPGP fingerprint: `B8E9 861C 8B84 BD61 0A42 848D 4091 07B0 0C16 B500`
- Optional Nostr DM: `m@testls.bit`

Encrypt sensitive email reports with the OpenPGP key when possible.

Include:

- The app ID and version exactly as the Umbrel App Store shows them.
- The umbrelOS version and hardware architecture, such as amd64 or arm64.
- What an attacker gains, and what access they need to start.
- Steps to reproduce, ideally from a fresh install or the previous app version.
- Whether you want credit in the release notes, and the name to use.

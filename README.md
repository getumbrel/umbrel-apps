# Umbrel App Store Packages

This repository holds the app packages for the Umbrel App Store. Each top-level folder is one app.

Browse the store at https://apps.umbrel.com.

## Getting an App on Umbrel

The Umbrel App Store is a collection of the best self-hosted software, installed in a click. We keep it that way by being careful about what goes in.

That's a choice about our store, never about your Umbrel. Anyone can publish a [community app store](https://github.com/getumbrel/umbrel-community-app-store), and you can add one with a link. We don't review the apps in them, so add stores from developers you trust.

We're making some changes behind the scenes. While we do, we're focusing on apps that are already well established and on the ones Umbrel users ask for. We plan to open submissions back up once that work is done. We'll update this page when we do.

- **Want an app on Umbrel?** [Request it](#want-an-app-request-it).
- **Built something new?** [For now, start with a community app store](#built-an-app).
- **Develop an app people already rely on?** [Request it, or submit it yourself](#built-an-app).

### What makes a good fit

People trust their Umbrel with a lot: their photos, their files, the things they use every day. And they install from the App Store without having to vet each app themselves. Being careful about which apps we add is one of the ways we look out for them. So here's what we're looking for right now:

- **Established.** It has been around for a while, and people well beyond its authors already self-host it and rely on it.
- **Actively maintained.** Releases keep coming, and bugs and security issues get fixed.
- **Open and verifiable.** Official container images, ideally with public source code and a clear license.
- **At home on umbrelOS.** One click to install, and everything after that happens in the browser. See the [App Store Standard](#app-store-standard) below.

There's no star count to hit, and an app doesn't have to be big. Some of the best ones serve a small crowd well. What we ask is simpler: do the people it's for already know and trust it, and will it still be looked after a year from now?

### Want an app? Request it.

[Search the open app requests](https://github.com/getumbrel/umbrel-apps/issues?q=is%3Aissue+is%3Aopen+%22App+request%22+sort%3Areactions-%2B1-desc) and add a 👍 to the app you want, or [open a new one](https://github.com/getumbrel/umbrel-apps/issues/new?template=app-request.yml) if it isn't there yet. The 👍s tell us what to package next.

We look at every app request. When an app is a good fit, we package and test it ourselves. An app request is all it takes from you. No code, no pull request.

Not every app will be a fit, and we start with the ones the most people are asking for.

Much of the App Store was packaged by community members, and it's better for their work. For now, we're doing the packaging ourselves. It gets apps in faster, keeps them consistent, and means nobody spends a weekend on a pull request that waits in a queue. So if you don't develop the app, please request it rather than package it. Pull requests that were already open go through the same process, including those for new apps. If we close yours, you'd be very welcome to submit it again when submissions reopen.

### Built an app?

**If it's new, start with a community app store.** A [community app store](https://github.com/getumbrel/umbrel-community-app-store) is an app store of your own. Your app installs and runs on umbrelOS just like one from the App Store. You publish and update whenever you like, with no review and no queue. People add your store to their Umbrel once, with a link, and your apps and updates show up for them from then on. Your coding agent can do the packaging with you: point it at this repository and have it read `AGENTS.md`.

A new app can be brilliant and still not be one we can add right now. With a community app store, you don't have to wait for us. People can install your app today. That's why new and personal projects start there for now. If people come to rely on your app in the meantime, request it. We'd be glad to take another look. And when submissions reopen, you'd be very welcome to submit it.

**If people already rely on it, we want to hear from you.** [Open an app request](https://github.com/getumbrel/umbrel-apps/issues/new?template=app-request.yml) and mention that you develop the app. Or, if you'd rather own the package yourself, send your coding agent to this repository and have it read `AGENTS.md`. It points the agent to the right skill in `.agents/skills/` for packaging and testing.

**Not sure which one you are?** [Open an app request](https://github.com/getumbrel/umbrel-apps/issues/new?template=app-request.yml) and tell us about the app. We'd rather answer a question than close a pull request.

### Keeping apps up to date

We update most of the apps in the App Store ourselves, usually soon after a new version is released. Bigger updates can take a little longer, because we test the upgrade first.

When we add a new app, we take on its updates by default. Developers who'd rather ship their own updates are welcome to, by opening a pull request for each new version. If that's already how your app works, nothing changes.

If you don't develop the app, there's no need to open a pull request when a new version comes out. If the app has fallen behind or something isn't working, [open a package issue](https://github.com/getumbrel/umbrel-apps/issues/new?template=package-issue.yml) and we'll look into it.

## App Store Standard

Every app package should be understandable from the browser after install. It should open to a web UI, setup flow, login page, or status page that gives users a clear next step without SSH, CLI access, log scraping, or manual file edits.

Beyond that, apps should feel natural on umbrelOS: sensible defaults, browser-based setup, predictable updates, and careful handling of user data. Some apps need special setup or expose advanced controls, but the default path should be clear from the browser.

## App Store Badges

After an app is published, developers can use generated Umbrel App Store badges in their own README, website, or release notes.

App-specific badges, using Immich as an example:

[![Get Immich on umbrelOS](https://apps.umbrel.com/api/app/immich/badge-dark.svg)](https://apps.umbrel.com/app/immich)
[![Get Immich on umbrelOS](https://apps.umbrel.com/api/app/immich/badge-light.svg)](https://apps.umbrel.com/app/immich)

```text
https://apps.umbrel.com/api/app/<app-id>/badge-dark.svg
https://apps.umbrel.com/api/app/<app-id>/badge-light.svg
```

Generic badges:

[![Get it on umbrelOS](https://apps.umbrel.com/badge-dark.svg)](https://apps.umbrel.com)
[![Get it on umbrelOS](https://apps.umbrel.com/badge-light.svg)](https://apps.umbrel.com)

```text
https://apps.umbrel.com/badge-dark.svg
https://apps.umbrel.com/badge-light.svg
```

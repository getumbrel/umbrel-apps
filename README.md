# Umbrel App Store Packages

This repository holds the app packages for the Umbrel App Store. Each top-level folder is one app.

Browse the store at https://apps.umbrel.com.

## Getting an App on Umbrel

While we make some changes to umbrelOS, we're packaging and testing most new apps ourselves.

If you've helped package an app for Umbrel, thank you. So much of the App Store is here because of you.

If you already have a pull request open, there's nothing else you need to do. We'll review it and reply there.

### Want an app on Umbrel?

For now, if you don't develop or maintain the app, **please request it instead of opening a pull request.**

[Search the app requests](https://github.com/getumbrel/umbrel-apps/issues?q=is%3Aissue+is%3Aopen+%22App+request%22+sort%3Areactions-%2B1-desc) and add a 👍 to the app you'd like to see, or [open a new request](https://github.com/getumbrel/umbrel-apps/issues/new?template=app-request.yml) if it isn't there yet. This helps us decide what to package next.

### Built an app?

If you develop or maintain an app that people already self-host and rely on, **you're welcome to open a pull request directly.** You can also [request the app](https://github.com/getumbrel/umbrel-apps/issues/new?template=app-request.yml) and leave the packaging to us.

Your app doesn't have to be big. Some of the best ones serve a small community well.

**If your app is just getting started,** a [community app store](https://github.com/getumbrel/umbrel-community-app-store) is a great way to get it into people's hands. Anyone can add your store with a link. Your apps install and run on umbrelOS just like App Store apps, and you can ship updates whenever you like.

We don't review apps in community app stores, so only add stores from developers you trust.

Not sure where your app fits? [Tell us about it in an app request](https://github.com/getumbrel/umbrel-apps/issues/new?template=app-request.yml). We'd be happy to help.

Using a coding agent? Have it read [`AGENTS.md`](AGENTS.md) before packaging for either store.

### Keeping apps up to date

We update most App Store apps ourselves. Developers who ship their own updates can keep opening a pull request for each new version. If an app has fallen behind or something isn't working, [open a package issue](https://github.com/getumbrel/umbrel-apps/issues/new?template=package-issue.yml).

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

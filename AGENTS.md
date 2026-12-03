# Umbrel Apps Agent Guide

Use the relevant repo-local skill in `.agents/skills/`.

- Package an existing upstream app for the App Store or a community app store: `umbrel-package-app`
- Update an existing App Store package: `umbrel-update-app`
- Test or verify an App Store package: `umbrel-test-app`
- Build a self-hosted app that can be packaged for the App Store: `umbrel-develop-app`

Before preparing a pull request to this repository, read "Getting an App on Umbrel" in `README.md`. It says which apps the App Store takes and who submits them. If the user or the app doesn't fit, help them open an app request or publish to a community app store instead, as the README describes.

Keep changes scoped to the requested app unless the task explicitly requires shared changes.

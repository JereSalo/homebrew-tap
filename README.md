# homebrew-tap

Homebrew tap for [Displace](https://displaceapp.com), a macOS app that lets you arrange your displays freely and control how the cursor moves between them.

## Install

```sh
brew install --cask jeresalo/tap/displace
```

The main download lives at [displaceapp.com](https://displaceapp.com). This tap is an alternate install path. Both Displace's built-in updater and `brew upgrade` are supported.

### Upgrading from Displace 2.3.0 or earlier

Homebrew installations created with Displace 2.3.0 or earlier may need a one-time migration because an old receipt could remove profiles, settings, and license information during an upgrade. This is because the uninstall command removed them (now it doesn't), and I wasn't aware that `uninstall` is run internally by Homebrew when performing an upgrade, erasing user preferences.

For updating safely from old versions you have two possible paths:

1. Upgrade through Homebrew, trusting the migration helpers that prevent settings erasure.

   ```sh
   brew trust --cask jeresalo/tap/displace-homebrew-migration
   brew trust --formula jeresalo/tap/displace-homebrew-migration-check
   brew upgrade --cask jeresalo/tap/displace
   ```

2. Update through Displace's built-in updater by selecting `Check for Updates...` from the menu bar. Once it's on version 2.3.1 or later, you can upgrade with `brew upgrade --cask jeresalo/tap/displace` without the need to run any additional commands.

## Uninstall

```sh
brew uninstall --cask displace
```

Homebrew preserves settings and license activation. If your Homebrew installation is on Displace 2.3.0 or older, settings and license activation may be deleted on uninstall, so be careful. For a full cleanup, use `Settings > Diagnostics > Uninstall Displace` inside the app, where you'll be able to choose whether to keep or delete your configuration files.

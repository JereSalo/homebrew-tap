cask "displace" do
  version "2.3.2"
  sha256 "818b18804c6386276853c9989d5b742740237c7affd7e896594f949cac28ff4f"

  url "https://api.displaceapp.com/download/#{version}",
      verified: "api.displaceapp.com/"
  name "Displace"
  desc "Arrange displays and move across them your way"
  homepage "https://displaceapp.com/"

  livecheck do
    url "https://api.displaceapp.com/appcast.xml"
    strategy :sparkle, &:short_version
  end

  auto_updates true
  depends_on cask: "jeresalo/tap/displace-homebrew-migration"
  depends_on formula: "jeresalo/tap/displace-homebrew-migration-check"
  depends_on macos: :sonoma

  app "Displace.app"

  # After an update the helper LaunchAgent's binary gets a new cdhash, which
  # leaves launchd's cached launch constraint stale and crash-loops the helper
  # until it's re-registered from a running app instance. Run the app's headless
  # heal mode so a `brew upgrade` with the app closed still leaves the helper
  # alive (it boots the wedged job out, re-registers, waits for a live
  # heartbeat, then exits on its own). Best-effort, so a heal hiccup never fails
  # the upgrade; the app also heals itself on its next normal launch.
  #
  # This was motivated by an uncommon bug I discovered, but I'd rather prevent
  # any possible issues in which the user is left with their displays on zigzag
  # while Displace is closed.
  postflight do
    system_command "/usr/bin/open",
                   args:         ["-ngj", "#{appdir}/Displace.app", "--args", "--heal-helper"],
                   must_succeed: false
  end

  # Homebrew runs uninstall artifacts during upgrades. Never invoke Displace's
  # full uninstaller here because it removes the license and user settings.
  # Normal `brew uninstall` intentionally preserves them. Users who want a full
  # cleanup should use Settings > Diagnostics > Uninstall Displace.
  uninstall quit: "com.jeresalo.Displace"

  zap trash: [
    "~/Library/Application Support/Displace",
    "~/Library/Caches/com.jeresalo.Displace",
    "~/Library/HTTPStorages/com.jeresalo.Displace",
    "~/Library/HTTPStorages/com.jeresalo.Displace.binarycookies",
    "~/Library/Logs/Displace",
    "~/Library/Preferences/com.jeresalo.Displace.plist",
    "~/Library/Saved Application State/com.jeresalo.Displace.savedState",
  ]
end

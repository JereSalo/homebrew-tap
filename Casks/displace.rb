cask "displace" do
  version "2.3.0"
  sha256 "173d41229a2ff7f5e766952ed04cdd01d7a38aeb80dac120529f0f5d9f9f5e88"

  url "https://api.displaceapp.com/download/#{version}",
      verified: "api.displaceapp.com/"
  name "Displace"
  desc "Arrange displays and move across them your way"
  homepage "https://displaceapp.com/"

  livecheck do
    url "https://api.displaceapp.com/appcast.xml"
    strategy :sparkle, &:short_version
  end

  disable! date: "2026-08-10", because: "older Homebrew receipts can erase Displace settings during an upgrade"

  auto_updates true
  depends_on macos: :sonoma

  app "Displace.app"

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

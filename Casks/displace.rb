cask "displace" do
  version "3.0.0"
  sha256 "ef79a1fe55d5a1cad8274949ec3aece237369cf189a11c22e3aa6b6a3c2a1bf9"

  url "https://api.displaceapp.com/download/#{version}"
  name "Displace"
  desc "Arrange displays and move across them your way"
  homepage "https://displaceapp.com/"

  livecheck do
    url "https://api.displaceapp.com/appcast.xml"
    strategy :sparkle, &:short_version
  end

  auto_updates true
  # BEGIN legacy Homebrew receipt protection
  # Homebrew's loader has a local variable named cask while it evaluates this block.
  receipt_version = @cask.installed_version
  legacy_receipt = receipt_version && Version.new(receipt_version) < Version.new("2.3.1")
  safe_installed_app = false
  if legacy_receipt
    installed_app = Pathname(appdir)/"Displace.app"
    requirement = 'anchor apple generic and identifier "com.jeresalo.Displace" and ' \
                  'certificate leaf[subject.OU] = "MJJ3VH6CT8"'
    signature_matches = Kernel.system(
      "/usr/bin/codesign",
      "--verify",
      "--deep",
      "--strict",
      "--all-architectures",
      "-R=#{requirement}",
      installed_app.to_s,
      out: File::NULL,
      err: File::NULL,
    )
    if signature_matches
      bundle_version = ::Homebrew::BundleVersion.from_info_plist(installed_app/"Contents/Info.plist")
      installed_version = bundle_version&.short_version
      safe_installed_app = !installed_version.nil? && Version.new(installed_version) >= Version.new("2.3.1")
    end
  end
  if legacy_receipt && !safe_installed_app
    depends_on cask: "jeresalo/tap/displace-homebrew-migration"
    depends_on formula: "jeresalo/tap/displace-homebrew-migration-check"
  end
  # END legacy Homebrew receipt protection

  depends_on macos: :sonoma

  app "Displace.app"

  # Homebrew runs uninstall artifacts during upgrades. Never invoke Displace's
  # full uninstaller here because it removes the license and user settings.
  # Receipts created by this cask preserve them. Legacy receipts receive the
  # migration dependencies above before an upgrade. Users who want a full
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

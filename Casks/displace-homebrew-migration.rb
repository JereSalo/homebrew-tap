cask "displace-homebrew-migration" do
  version "2.3.2"
  sha256 "818b18804c6386276853c9989d5b742740237c7affd7e896594f949cac28ff4f"

  url "https://api.displaceapp.com/download/#{version}",
      verified: "api.displaceapp.com/"
  name "Displace Homebrew Migration"
  desc "Protects settings and licenses while upgrading legacy Displace receipts"
  homepage "https://displaceapp.com/"

  livecheck do
    skip "frozen compatibility bridge"
  end

  depends_on macos: :sonoma

  installer script: {
    executable:   "Displace.app/Contents/MacOS/Displace",
    args:         [
      "--prepare-homebrew-migration",
      "--homebrew-caskroom",
      "#{HOMEBREW_PREFIX}/Caskroom",
    ],
    sudo:         false,
    must_succeed: true,
  }

  uninstall quit: "com.jeresalo.Displace"
end

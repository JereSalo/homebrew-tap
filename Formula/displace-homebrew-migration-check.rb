class DisplaceHomebrewMigrationCheck < Formula
  desc "Fails closed when a vulnerable Displace app remains before a Homebrew upgrade"
  homepage "https://displaceapp.com/"
  url "https://api.displaceapp.com/download/2.3.2"
  sha256 "818b18804c6386276853c9989d5b742740237c7affd7e896594f949cac28ff4f"

  def install
    require "json"

    metadata = HOMEBREW_PREFIX/"Caskroom/displace/.metadata"
    config_path = metadata/"config.json"
    receipt_exists = Dir.glob((metadata/"**/INSTALL_RECEIPT.json").to_s).any?

    if config_path.exist?
      config = JSON.parse(config_path.read)
      appdir = nil
      %w[default env explicit].each do |layer|
        candidate = config.dig(layer, "appdir")
        appdir = candidate if candidate
      end
      odie "Displace Homebrew receipt has no absolute appdir" if appdir.nil? || !appdir.start_with?("/")
      app = Pathname(appdir)/"Displace.app"
      if app.exist?
        identifier = Utils.safe_popen_read(
          "/usr/bin/plutil", "-extract", "CFBundleIdentifier", "raw", "-o", "-", app/"Contents/Info.plist"
        ).strip
        installed_version = Utils.safe_popen_read(
          "/usr/bin/plutil", "-extract", "CFBundleShortVersionString", "raw", "-o", "-", app/"Contents/Info.plist"
        ).strip
        if identifier != "com.jeresalo.Displace"
          odie "Displace Homebrew migration guard did not leave the official app"
        end
        if Version.new(installed_version) < Version.new("2.3.1")
          odie "Displace Homebrew migration guard did not neutralize the old receipt"
        end
        requirement = "anchor apple generic and identifier \"com.jeresalo.Displace\" and " \
                      "certificate leaf[subject.OU] = \"MJJ3VH6CT8\""
        system "/usr/bin/codesign", "--verify", "--deep", "--strict",
               "-R=#{requirement}",
               app
      end
    elsif receipt_exists
      odie "Displace Homebrew receipt exists but its appdir cannot be verified"
    end

    (share/"displace-homebrew-migration").write("verified\n")
  end

  test do
    assert_path_exists share/"displace-homebrew-migration"
  end
end

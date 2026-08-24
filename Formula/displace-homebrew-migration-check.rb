class DisplaceHomebrewMigrationCheck < Formula
  desc "Fails closed when a vulnerable Displace app remains before a Homebrew upgrade"
  homepage "https://displaceapp.com/"
  url "https://api.displaceapp.com/download/2.3.2", using: :nounzip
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
      verify_receipt_target(app)
    elsif receipt_exists
      odie "Displace Homebrew receipt exists but its appdir cannot be verified"
    end

    (share/"displace-homebrew-migration").write("verified\n")
  end

  def verify_receipt_target(app)
    status = begin
      app.lstat
      :present
    rescue Errno::ENOENT
      :missing
    rescue Errno::EACCES, Errno::EPERM
      :unreadable
    end

    verify_safe_displace_app(app) if status == :present
    verify_installed_migration_guard if status == :unreadable
  end

  def verify_installed_migration_guard
    require "json"

    guard_root = HOMEBREW_PREFIX/"Caskroom/displace-homebrew-migration"
    receipt_path = guard_root/".metadata/INSTALL_RECEIPT.json"
    odie "Displace appdir is unreadable and the migration guard did not run" unless receipt_path.exist?

    receipt = JSON.parse(receipt_path.read)
    main_receipt_path = HOMEBREW_PREFIX/"Caskroom/displace/.metadata/INSTALL_RECEIPT.json"
    unless main_receipt_path.exist?
      odie "Displace appdir is unreadable and the installed receipt cannot be dated"
    end
    main_receipt = JSON.parse(main_receipt_path.read)
    guard_time = receipt["time"]
    main_time = main_receipt["time"]
    guard_is_newer = guard_time.is_a?(Integer) && main_time.is_a?(Integer) && guard_time > main_time
    odie "Displace appdir is unreadable and the migration guard receipt is stale" unless guard_is_newer
    guard_version = receipt.dig("source", "version")
    if guard_version.nil? || Version.new(guard_version) < Version.new("2.3.1")
      odie "Displace appdir is unreadable and the migration guard receipt is not safe"
    end
    verify_safe_displace_app(guard_root/guard_version/"Displace.app")
  end

  def verify_safe_displace_app(app)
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
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", "--all-architectures",
           "-R=#{requirement}",
           app
  end

  test do
    assert_path_exists share/"displace-homebrew-migration"
  end
end

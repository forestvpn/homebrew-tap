# Rendered from releases.json by packaging/install/render.py --formula; never edit the result.
class Fv < Formula
  desc "ForestVPN command-line client"
  homepage "https://fvpn.net/"
  version "0.38.0"
  license :cannot_represent

  depends_on :macos

  if Hardware::CPU.arm?
    url "https://github.com/forestvpn/downloads/releases/download/fvpn-downloads/fv-files/0.38.0/fv-0.38.0-macos-aarch64.tar.gz"
    mirror "https://downloads.fvpn.net/fv-files/0.38.0/fv-0.38.0-macos-aarch64.tar.gz"
    sha256 "cc6ee25cfef7ea740144be852c8f573dc804d548924cbda7ec3709bae1c54d1d"
  else
    url "https://github.com/forestvpn/downloads/releases/download/fvpn-downloads/fv-files/0.38.0/fv-0.38.0-macos-x86_64.tar.gz"
    mirror "https://downloads.fvpn.net/fv-files/0.38.0/fv-0.38.0-macos-x86_64.tar.gz"
    sha256 "015c2d14d83a68e5cea1407d64560a055d293ff21ce8f2e857fb37b45f7b8ab7"
  end

  def install
    bin.install "fv"
  end

  # /etc/forestvpn, not the Homebrew prefix: your user owns the prefix, and root must not read its key from there.
  service do
    run [opt_bin/"fv", "up", "--state", "/etc/forestvpn", "--run-dir", "/var/run/forestvpn",
         "--ctl", "--http-port", "0", "--pair", "on-demand"]
    require_root true
    # Always: `fv ctl identity_replace` exits 0 to be started again. `brew services stop` unloads the job.
    keep_alive true
    log_path "/var/log/forestvpn.log"
    error_log_path "/var/log/forestvpn.log"
  end

  def caveats
    <<~EOS
      Start it with your account:  sudo brew services start fv
      Then ask for the code to type in the ForestVPN app:  sudo fv ctl pair_begin
      The service makes its files root's. So before `brew upgrade` or `brew uninstall`, stop it and take them back:
        sudo brew services stop fv
        sudo chown -R "$(id -un)" "$(brew --cellar fv)"
      After an upgrade start it again.
      macOS names the tunnel interface utunN: `sudo fv show` prints it.
      fv takes neither your default route nor DNS. With `fv up`, a
      program you bind to the tunnel (`curl --interface utunN`) goes
      through it.
      To send all of this Mac through ForestVPN, use the ForestVPN app.
    EOS
  end

  test do
    assert_equal "fv #{version}\n", shell_output("#{bin}/fv --version")
  end
end

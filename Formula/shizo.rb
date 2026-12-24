class Shizo < Formula
  desc "Fail-closed PreToolUse hook that allowlists Claude Code Bash commands"
  homepage "https://github.com/MKuckert/shizo"
  # Only the platforms with a release archive are supported; on anything
  # else the formula has no url and brew fails loudly at install time.
  if OS.mac? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/shizo/releases/download/v0.11/shizo_0.11_darwin_amd64.tar.gz"
    sha256 "11bcf4e9142a5003e7a083bc06133fe9c1cf6312948599b5fe61dfd7e154af49"
  elsif OS.mac? && Hardware::CPU.arm?
    url "https://github.com/MKuckert/shizo/releases/download/v0.11/shizo_0.11_darwin_arm64.tar.gz"
    sha256 "c9047c1c667c4f7c45e382c1cb8276ac77a426dacb2a6a2ef249c7c4e12e7357"
  elsif OS.linux? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/shizo/releases/download/v0.11/shizo_0.11_linux_amd64.tar.gz"
    sha256 "a9cd632cbc7816ee28d0a8680b2ea4a676fa8b82424acd9ec413bdd86f821366"
  elsif OS.linux? && Hardware::CPU.arm?
    url "https://github.com/MKuckert/shizo/releases/download/v0.11/shizo_0.11_linux_arm64.tar.gz"
    sha256 "47e9a57451bb80266450811b8b401c5af8832bbdbd54ccb6615fbf58a54b1341"
  end
  license "MIT"

  livecheck do
    url "https://github.com/MKuckert/shizo/releases"
    # GitHub renders the asset list client-side, so the static HTML only
    # contains /releases/tag/ links (no /releases/download/).
    regex(%r{href=.*?releases/tag/v?(\d+(?:\.\d+)+)\.*}i)
  end

  def install
    # shizo.sh locates the binary next to itself, so both live in bin.
    # The release archive ships shizo.sh without the exec bit; the hook
    # command is invoked directly, so restore it.
    bin.install "shizo", "shizo.sh"
    (bin/"shizo.sh").chmod 0755
    # Starter rules, example sandbox profile, editor grammar, pi extension.
    pkgshare.install "conf"
  end

  def caveats
    <<~EOS
      shizo reads its policy from ~/.shizo. Create the starter rules and
      register the hook with:

        mkdir -p ~/.shizo/global ~/.shizo/logs ~/.shizo/attestations
        cp #{opt_pkgshare}/conf/global-rules.starter ~/.shizo/global/rules
        shizo attest --global
        shizo install claude-hook --global

      The hook command is #{opt_bin}/shizo.sh. Your sandbox must grant
      read access to it and to ~/.shizo, and write access to ~/.shizo/logs.
    EOS
  end

  test do
    assert_match "shizo", shell_output("#{bin}/shizo --version")
    assert_path_exists bin/"shizo.sh"
    assert_predicate bin/"shizo.sh", :executable?
    assert_path_exists pkgshare/"conf/global-rules.starter"
  end
end

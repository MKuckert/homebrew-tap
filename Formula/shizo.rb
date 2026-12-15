class Shizo < Formula
  desc "Fail-closed PreToolUse hook that allowlists Claude Code Bash commands"
  homepage "https://github.com/MKuckert/shizo"
  # Only the platforms with a release archive are supported; on anything
  # else the formula has no url and brew fails loudly at install time.
  if OS.mac? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/shizo/releases/download/v0.10/shizo_0.10_darwin_amd64.tar.gz"
    sha256 "8f2c53fc125d467df476844a86f5f9bdb8a2c6dba80fd2d847487f52dcccc803"
  elsif OS.mac? && Hardware::CPU.arm?
    url "https://github.com/MKuckert/shizo/releases/download/v0.10/shizo_0.10_darwin_arm64.tar.gz"
    sha256 "e760eedafa78fa2ab95ba570897efd6de82d0b91710b9a579472084541fe0cee"
  elsif OS.linux? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/shizo/releases/download/v0.10/shizo_0.10_linux_amd64.tar.gz"
    sha256 "9fa58842ca8fdd773866a60ad56d28d62ae317df3466e6884617ef5ac8776518"
  elsif OS.linux? && Hardware::CPU.arm?
    url "https://github.com/MKuckert/shizo/releases/download/v0.10/shizo_0.10_linux_arm64.tar.gz"
    sha256 "2c8cfa3cd2abbe5cf88e032c4db75808dcb1809052e52c3113b99c4493592c76"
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

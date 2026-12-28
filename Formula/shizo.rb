class Shizo < Formula
  desc "Fail-closed PreToolUse hook that allowlists Claude Code Bash commands"
  homepage "https://github.com/MKuckert/shizo"
  # Only the platforms with a release archive are supported; on anything
  # else the formula has no url and brew fails loudly at install time.
  if OS.mac? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/shizo/releases/download/v0.12/shizo_0.12_darwin_amd64.tar.gz"
    sha256 "c7f74e0d61f567f5a6f594c2afe9aab73b126a9c0350cc384e9dd3482eb720c5"
  elsif OS.mac? && Hardware::CPU.arm?
    url "https://github.com/MKuckert/shizo/releases/download/v0.12/shizo_0.12_darwin_arm64.tar.gz"
    sha256 "33447617024dea721dc9dbe3649658d5b722fb35e9053eb70fe68f20e3e88ba3"
  elsif OS.linux? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/shizo/releases/download/v0.12/shizo_0.12_linux_amd64.tar.gz"
    sha256 "22b35b700016ff5a28bdfafd08906d75591fb5bb64441e4a2947591c5bf1ac6f"
  elsif OS.linux? && Hardware::CPU.arm?
    url "https://github.com/MKuckert/shizo/releases/download/v0.12/shizo_0.12_linux_arm64.tar.gz"
    sha256 "988e3e142f0da3655cfa4bc7e29053d5a4f7e69387c474d3b555c011c3baa9c0"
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

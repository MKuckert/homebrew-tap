class Shizo < Formula
  desc "Fail-closed PreToolUse hook that allowlists Claude Code Bash commands"
  homepage "https://github.com/MKuckert/shizo"
  # Only the platforms with a release archive are supported; on anything
  # else the formula has no url and brew fails loudly at install time.
  if OS.mac? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/shizo/releases/download/v0.7/shizo_0.7_darwin_amd64.tar.gz"
    sha256 "3b0b05e78881701f04ac86d4b8e38f00922626f3f4a2f0ee155e9f2b7c73f2f4"
  elsif OS.mac? && Hardware::CPU.arm?
    url "https://github.com/MKuckert/shizo/releases/download/v0.7/shizo_0.7_darwin_arm64.tar.gz"
    sha256 "3f924379431247fb1427cec952cf62bdd22fd8e283c2b400ec64bdbc4e7ee538"
  elsif OS.linux? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/shizo/releases/download/v0.7/shizo_0.7_linux_amd64.tar.gz"
    sha256 "800ace8323f4a727ae1ddf37efe25166a1f339c5fe952e48af48cf0cd49aa99b"
  elsif OS.linux? && Hardware::CPU.arm?
    url "https://github.com/MKuckert/shizo/releases/download/v0.7/shizo_0.7_linux_arm64.tar.gz"
    sha256 "663f72372f01c8b05363b035806fcf852df8c2f8ec01827bbdb15574c8e4f20c"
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

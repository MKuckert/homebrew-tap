class QuestionDesk < Formula
  desc "Desktop app answering Claude Code's AskUserQuestion over MCP"
  homepage "https://github.com/MKuckert/question_desk"
  # Only the platforms with a release archive are supported; on anything
  # else the formula has no url and brew fails loudly at install time.
  if OS.mac? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.5.0/question-desk-v0.5.0-x86_64-apple-darwin.tar.gz"
    sha256 "02e5b963b0773a3108538aba16b99f08a8abac95f8c232fbffcb9782ff4af8df"
  elsif OS.mac? && Hardware::CPU.arm?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.5.0/question-desk-v0.5.0-aarch64-apple-darwin.tar.gz"
    sha256 "ea658d68d44428d0bdac5d30fc70318afb796851365794399100c3d129bac6a8"
  elsif OS.linux? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.5.0/question-desk-v0.5.0-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "00ce01406255970a9e5a0b07bf407aa30ec1c7eab238eeb9f86a2c1f43301c71"
  end
  license "MIT"

  livecheck do
    url "https://github.com/MKuckert/question_desk/releases"
    # GitHub renders the asset list client-side, so the static HTML only
    # contains /releases/tag/ links (no /releases/download/).
    regex(%r{href=.*?releases/tag/v?(\d+(?:\.\d+)+)\.*}i)
  end

  def install
    bin.install "question-desk"
  end

  def caveats
    <<~EOS
      Question Desk is a GUI app that needs a display: start it from a
      normal terminal (outside any sandbox) with

        question-desk

      It serves MCP on http://127.0.0.1:7457/mcp by default. Register it
      with Claude Code via

        claude mcp add --transport http --scope user question-desk http://127.0.0.1:7457/mcp
    EOS
  end

  test do
    # --version answers without opening the window, so it runs headless.
    assert_equal "question-desk #{version}", shell_output("#{bin}/question-desk --version").strip
  end
end

class QuestionDesk < Formula
  desc "Desktop app answering Claude Code's AskUserQuestion over MCP"
  homepage "https://github.com/MKuckert/question_desk"
  # Only the platforms with a release archive are supported; on anything
  # else the formula has no url and brew fails loudly at install time.
  if OS.mac? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.4.2/question-desk-v0.4.2-x86_64-apple-darwin.tar.gz"
    sha256 "e72c5aa20ac0e63e19d4809c0416a37aa653618bbf2606f0f6b3bdfe13571db2"
  elsif OS.mac? && Hardware::CPU.arm?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.4.2/question-desk-v0.4.2-aarch64-apple-darwin.tar.gz"
    sha256 "1767359446a0c69e0632b842437dcff4fe8cfb53435ab7a0bc5512ff0a2794df"
  elsif OS.linux? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.4.2/question-desk-v0.4.2-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "709df36ff562c3a0d3587b87a744af226ef71e1a9d1b622337aeb7c42029bb2d"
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

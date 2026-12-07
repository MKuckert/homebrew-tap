class QuestionDesk < Formula
  desc "Desktop app answering Claude Code's AskUserQuestion over MCP"
  homepage "https://github.com/MKuckert/question_desk"
  # Only the platforms with a release archive are supported; on anything
  # else the formula has no url and brew fails loudly at install time.
  if OS.mac? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.4.0/question-desk-v0.4.0-x86_64-apple-darwin.tar.gz"
    sha256 "816c3726f94b430e66dcb338bfc34464da93009b2a2cbfbba2f0662c18aca03f"
  elsif OS.mac? && Hardware::CPU.arm?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.4.0/question-desk-v0.4.0-aarch64-apple-darwin.tar.gz"
    sha256 "a897868c015fbfcb2edb3b94ca18cf255997c11bd7618087e6ffae993887b76a"
  elsif OS.linux? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.4.0/question-desk-v0.4.0-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "8f996a3f9bc5cfaca61fb19b66b76d14aee99337c2cfe6da9ba89ad5b1c97a32"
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

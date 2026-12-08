class QuestionDesk < Formula
  desc "Desktop app answering Claude Code's AskUserQuestion over MCP"
  homepage "https://github.com/MKuckert/question_desk"
  # Only the platforms with a release archive are supported; on anything
  # else the formula has no url and brew fails loudly at install time.
  if OS.mac? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.4.1/question-desk-v0.4.1-x86_64-apple-darwin.tar.gz"
    sha256 "3fa71df486423fc577e49c6d65a6ab7c4e5c16c5965f9aa24ca185e997ad23c7"
  elsif OS.mac? && Hardware::CPU.arm?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.4.1/question-desk-v0.4.1-aarch64-apple-darwin.tar.gz"
    sha256 "30d9fde62ad3414ea5b01c1f665f7acb9212dac952905e01845e1d519e002a52"
  elsif OS.linux? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.4.1/question-desk-v0.4.1-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "9de22c8a4805ef778ecfd8a56cf15e9420786087fc7629343a444a203b481ff1"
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

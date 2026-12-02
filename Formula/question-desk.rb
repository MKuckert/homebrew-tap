class QuestionDesk < Formula
  desc "Desktop app answering Claude Code's AskUserQuestion over MCP"
  homepage "https://github.com/MKuckert/question_desk"
  # Only the platforms with a release archive are supported; on anything
  # else the formula has no url and brew fails loudly at install time.
  if OS.mac? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.3.0/question-desk-v0.3.0-x86_64-apple-darwin.tar.gz"
    sha256 "d53ea7233765460d21bead0f7a9cbbba2f959e208c87192402731e5c82417e82"
  elsif OS.mac? && Hardware::CPU.arm?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.3.0/question-desk-v0.3.0-aarch64-apple-darwin.tar.gz"
    sha256 "f23bd5be29207c3af8ee025af09393a8d44ae7210aee0239ffc72ec018a28f3e"
  elsif OS.linux? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.3.0/question-desk-v0.3.0-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "e6b24203533a2b00a9aedc80580548e336b58a576f3ddc8a21d093f3e8d8799b"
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
    # The binary has no CLI flags and opens a window on start, which CI
    # runners cannot do; check that the right binary landed instead.
    assert_predicate bin/"question-desk", :executable?
    assert_match "ask_user_question", File.binread(bin/"question-desk")
  end
end

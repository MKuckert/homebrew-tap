class QuestionDesk < Formula
  desc "Desktop app answering Claude Code's AskUserQuestion over MCP"
  homepage "https://github.com/MKuckert/question_desk"
  # Only the platforms with a release archive are supported; on anything
  # else the formula has no url and brew fails loudly at install time.
  if OS.mac? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.1.0/question-desk-v0.1.0-x86_64-apple-darwin.tar.gz"
    sha256 "a319b4d757cfe04dfac006ad98940c0c9db19e6a25fde7cbc7659bb4b442c993"
  elsif OS.mac? && Hardware::CPU.arm?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.1.0/question-desk-v0.1.0-aarch64-apple-darwin.tar.gz"
    sha256 "25b08e4dded7bca40c6ab0d45517ddf97c40f6d5d091f0a07e751a682590d15e"
  elsif OS.linux? && Hardware::CPU.intel?
    url "https://github.com/MKuckert/question_desk/releases/download/v0.1.0/question-desk-v0.1.0-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "2a1753656cebc7b4fc424f0066571bcc04dbf406509de76112d3b60162ca9281"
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

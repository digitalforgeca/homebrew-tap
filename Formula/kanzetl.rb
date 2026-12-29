class Kanzetl < Formula
  desc "Git cold-storage archiver with pluggable secret backends for AI harnesses"
  homepage "https://github.com/digitalforgeca/kanzetl"
  url "https://github.com/digitalforgeca/kanzetl/archive/refs/tags/v1.4.1.tar.gz"
  sha256 "568242208d16580529e588f3fd13b2f894bc74e822a4c723f3b0d5f4a30577ac"
  license "MIT"
  head "https://github.com/digitalforgeca/kanzetl.git", branch: "main"

  depends_on "python@3.14"

  def install
    libexec.install "kanzetl", "bin"
    python = Formula["python@3.14"].opt_bin/"python3.14"
    inreplace libexec/"bin/kanzetl", "#!/usr/bin/env python3", "#!#{python} -P"
    chmod 0755, libexec/"bin/kanzetl"
    bin.install_symlink libexec/"bin/kanzetl"
  end

  def caveats
    <<~EOS
      To get started:
        1. Create a private GitHub repo (ensure SSH auth & github.com in ~/.ssh/known_hosts):
             gh repo create <you>/agent-archive --private
        2. Initialize kanzetl and wire your coding harness hooks:
             kanzetl init --repo <you>/agent-archive --install auto
        3. Preview safely before archiving:
             kanzetl status && kanzetl sync --dry-run
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kanzetl --version")
    cfg = testpath/"config.json"
    repo = testpath/"archive-repo"
    system bin/"kanzetl", "--config", cfg, "init", "--repo", "example/agent-archive", "--local-repo", repo
    assert_predicate cfg, :exist?
    assert_match "example/agent-archive", shell_output("#{bin}/kanzetl --config #{cfg} status")
    assert_match "backend=none", shell_output("#{bin}/kanzetl --config #{cfg} vault status")
  end
end

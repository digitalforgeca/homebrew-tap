class Kanzetl < Formula
  desc "Git cold-storage archiver and local secret vault for AI coding harnesses"
  homepage "https://github.com/digitalforgeca/kanzetl"
  url "https://github.com/digitalforgeca/kanzetl/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "d2c7c8a2def5b3b8930edd78ea30eef59ab11fa3e1df6a2a274764f2a40538ce"
  license "MIT"
  head "https://github.com/digitalforgeca/kanzetl.git", branch: "main"

  depends_on "python@3.14"

  def install
    libexec.install "kanzetl", "bin"
    python = Formula["python@3.14"].opt_bin/"python3.14"
    inreplace libexec/"bin/kanzetl", "#!/usr/bin/env python3", "#!#{python}"
    chmod 0755, libexec/"bin/kanzetl"
    bin.install_symlink libexec/"bin/kanzetl"
  end

  def caveats
    <<~EOS
      To get started:
        1. Create a private GitHub repo for your session archive:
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
  end
end

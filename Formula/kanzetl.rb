class Kanzetl < Formula
  desc "Git cold-storage archiver with pluggable secret backends for AI harnesses"
  homepage "https://github.com/digitalforgeca/kanzetl"
  url "https://github.com/digitalforgeca/kanzetl/archive/refs/tags/v1.5.1.tar.gz"
  sha256 "8d01273d9c2cb109c2dc88a3c26132841266c16a5203adffbcd556bcabd79f6e"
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
        1. Create a private Git repo on any service (GitHub, GitLab, Codeberg, Forgejo/Gitea, SSH, or bare NAS).
        2. Initialize kanzetl and wire your coding harness hooks:
             kanzetl init --repo git@gitlab.com:<you>/agent-archive.git --install auto
             # or GitHub shorthand: kanzetl init --repo <you>/agent-archive --install auto
        3. Preview safely before archiving:
             kanzetl status && kanzetl sync --dry-run
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kanzetl --version")
    cfg = testpath/"config.json"
    repo = testpath/"archive-repo"
    system bin/"kanzetl", "--config", cfg, "init", "--repo", "git@gitlab.com:example/agent-archive.git", "--branch", "archive", "--local-repo", repo
    assert_predicate cfg, :exist?
    out = shell_output("#{bin}/kanzetl --config #{cfg} status")
    assert_match "gitlab.com/example/agent-archive", out
    assert_match "branch=archive", out
    assert_match "backend=none", shell_output("#{bin}/kanzetl --config #{cfg} vault status")
  end
end

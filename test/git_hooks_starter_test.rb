# frozen_string_literal: true

# Tests for the starter git hooks in examples/git-hooks/checks-at-commit-and-push/.
# Each test builds a throwaway git repo, turns the starter hooks on, and commits or pushes in it.
# A fake `bundle` on PATH stands in for RuboCop, so the tests need only git, bash and Ruby.
#
# Run: ruby test/git_hooks_starter_test.rb

require "minitest/autorun"
require "fileutils"
require "open3"
require "tmpdir"

class GitHooksStarterTest < Minitest::Test
  HOOKS = File.expand_path("../examples/git-hooks/checks-at-commit-and-push", __dir__)

  def setup
    @dir = Dir.mktmpdir("starter-hooks")
    @repo = File.join(@dir, "repo")
    @bin = File.join(@dir, "bin")
    FileUtils.mkdir_p([@repo, @bin])
    fake_rubocop(passes: true)

    git "init", "-q", "-b", "main"
    git "config", "user.email", "test@example.com"
    git "config", "user.name", "Test"
    FileUtils.mkdir_p(File.join(@repo, ".githooks"))
    %w[pre-commit pre-push].each { |hook| FileUtils.cp(File.join(HOOKS, hook), File.join(@repo, ".githooks", hook)) }
    git "config", "core.hooksPath", ".githooks"
    write "README.md", "start\n"
    git "add", "README.md"
    git "commit", "-q", "-m", "start"
  end

  def teardown
    FileUtils.rm_rf(@dir)
  end

  def test_an_erb_only_commit_runs_the_erb_block
    write "app/views/show.html.erb", "<p>hi</p>\n"
    git "add", "."
    output, status = commit

    assert status.success?, output
    assert_includes output, "[pre-commit] ERB: 1 file(s)"
    refute_includes output, "RuboCop"
  end

  def test_a_failing_block_does_not_stop_the_blocks_after_it
    fake_rubocop(passes: false)
    write "app/models/visit.rb", "class Visit; end\n"
    write "app/views/show.html.erb", "<p>hi</p>\n"
    git "add", "."
    output, status = commit

    refute status.success?, "the commit should be refused"
    assert_includes output, "RuboCop found problems in the staged files"
    assert_includes output, "[pre-commit] ERB: 1 file(s)"
  end

  def test_a_passing_ruby_block_lets_the_commit_through
    write "app/models/visit.rb", "class Visit; end\n"
    git "add", "."
    output, status = commit

    assert status.success?, output
    assert_includes output, "[pre-commit] RuboCop: 1 file(s)"
  end

  def test_a_commit_with_no_file_of_any_linted_kind_passes_quietly
    write "README.md", "changed\n"
    git "add", "."
    output, status = commit

    assert status.success?, output
    refute_includes output, "[pre-commit]"
  end

  def test_an_unstaged_edit_does_not_fail_the_commit
    fake_rubocop(passes: true, fail_on: "broken")
    write "app/models/visit.rb", "class Visit; end\n"
    git "add", "."
    write "app/models/visit.rb", "broken\n"
    output, status = commit

    assert status.success?, output
  end

  def test_a_push_runs_the_erb_block_over_the_pushed_commits
    remote = File.join(@dir, "remote.git")
    system("git", "init", "-q", "--bare", remote, exception: true)
    git "remote", "add", "origin", remote
    git "push", "-q", "--no-verify", "origin", "main" # set up the remote; the hook needs origin/main
    git "fetch", "-q", "origin"
    git "checkout", "-q", "-b", "feature"
    write "app/views/show.html.erb", "<p>hi</p>\n"
    git "add", "."
    git "commit", "-q", "--no-verify", "-m", "skip the commit hook, as a rebase would"
    output, status = run_in_repo("git", "push", "origin", "feature")

    assert status.success?, output
    assert_includes output, "[pre-commit] ERB: 1 file(s)"
  end

  private

  # A stand-in for `bundle exec rubocop`. It passes or fails; with fail_on, it fails only when a
  # checked file contains that text, which shows whether it read the staged copy or the disk.
  def fake_rubocop(passes:, fail_on: nil)
    script = if fail_on
               %(#!/usr/bin/env bash\nfor f in "$@"; do [ -f "$f" ] && grep -q #{fail_on} "$f" && exit 1; done\nexit 0\n)
             else
               "#!/usr/bin/env bash\nexit #{passes ? 0 : 1}\n"
             end
    path = File.join(@bin, "bundle")
    File.write(path, script)
    File.chmod(0o755, path)
  end

  def write(relative, text)
    path = File.join(@repo, relative)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  def commit = run_in_repo("git", "commit", "-m", "change")

  def git(*args)
    output, status = run_in_repo("git", *args)
    raise "git #{args.join(" ")} failed: #{output}" unless status.success?
  end

  def run_in_repo(*command)
    env = { "PATH" => "#{@bin}:#{ENV.fetch("PATH")}", "GIT_CONFIG_GLOBAL" => File::NULL }
    Open3.capture2e(env, *command, chdir: @repo)
  end
end

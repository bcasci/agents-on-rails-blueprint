# frozen_string_literal: true

# Tests for the starter runner and hooks: bin/checks and config/harness.yml from
# examples/ci-and-pull-request/one-command-runs-every-check/, and the git hooks from
# examples/git-hooks/checks-at-commit-and-push/. Each test builds a throwaway git repo with them and
# commits, pushes or runs bin/ci in it. A fake linter on PATH stands in for real tools, so the
# tests need git, bash, Ruby and the activesupport gem (for Rails' bin/ci).
#
# Run: ruby test/checks_runner_test.rb

require "minitest/autorun"
require "date"
require "fileutils"
require "open3"
require "tmpdir"
require "yaml"

class ChecksRunnerTest < Minitest::Test
  EXAMPLES = File.expand_path("../examples", __dir__)
  RUNNER = File.join(EXAMPLES, "ci-and-pull-request/one-command-runs-every-check")
  HOOKS = File.join(EXAMPLES, "git-hooks/checks-at-commit-and-push")

  # Fails when any file it is given contains BAD. With --out PATH it writes an XML report there.
  FAKE_LINT = <<~BASH
    #!/usr/bin/env bash
    out=""; files=()
    while [ $# -gt 0 ]; do
      case "$1" in --out) out="$2"; shift 2 ;; *) files+=("$1"); shift ;; esac
    done
    echo "checked ${#files[@]} file(s): ${files[*]}"
    [ -n "$out" ] && echo "<report files=\\"${#files[@]}\\"/>" > "$out"
    for f in "${files[@]}"; do grep -q BAD "$f" && { echo "BAD in $f"; exit 1; }; done
    exit 0
  BASH

  def setup
    @dir = Dir.mktmpdir("checks-runner")
    @repo = File.join(@dir, "repo")
    @bin = File.join(@dir, "bin")
    FileUtils.mkdir_p([@repo, @bin])
    executable(File.join(@bin, "fake-lint"), FAKE_LINT)
    executable(File.join(@bin, "always-fails"), "#!/usr/bin/env bash\necho failing; exit 1\n")

    git "init", "-q", "-b", "main"
    git "config", "user.email", "test@example.com"
    git "config", "user.name", "Test"
    FileUtils.mkdir_p(File.join(@repo, "bin"))
    FileUtils.cp(File.join(RUNNER, "checks"), File.join(@repo, "bin/checks"))
    FileUtils.cp(File.join(RUNNER, "ci"), File.join(@repo, "bin/ci"))
    FileUtils.mkdir_p(File.join(@repo, "config"))
    FileUtils.cp(File.join(RUNNER, "ci.rb"), File.join(@repo, "config/ci.rb"))
    write "config/boot.rb", "# In a Rails app this sets up Bundler; the test needs nothing here.\n"
    FileUtils.mkdir_p(File.join(@repo, ".githooks"))
    %w[pre-commit pre-push].each { |hook| FileUtils.cp(File.join(HOOKS, hook), File.join(@repo, ".githooks", hook)) }
    git "config", "core.hooksPath", ".githooks"
    write ".gitignore", "tmp/\n"
    steps [
      { "name" => "ruby", "command" => "fake-lint", "files" => ["*.rb"], "when" => %w[commit push ci] },
      { "name" => "erb", "command" => "fake-lint", "files" => ["*.erb"], "when" => %w[commit push ci] }
    ]
    git "add", "."
    git "commit", "-q", "--no-verify", "-m", "start"
  end

  def teardown
    FileUtils.rm_rf(@dir)
  end

  # --- Skipping by file pattern ---

  def test_a_step_whose_files_match_nothing_staged_is_skipped_and_the_others_run
    write "app/views/show.html.erb", "<p>hi</p>\n"
    git "add", "."
    output, status = commit

    assert status.success?, output
    assert_match(/^skip\s+ruby\s+no changed file matches \*\.rb/, output)
    assert_match(/^pass\s+erb\s+tmp\/checks\/erb\.log/, output)
    assert_includes read("tmp/checks/erb.log"), "checked 1 file(s): app/views/show.html.erb"
  end

  def test_a_step_without_files_always_runs
    add_step "name" => "whole", "command" => "fake-lint", "when" => %w[commit]
    write "README.md", "hello\n"
    git "add", "."
    output, status = commit

    assert status.success?, output
    assert_match(/^pass\s+whole/, output)
  end

  # --- Run every step, or stop at a fail_fast step ---

  def test_every_step_runs_after_a_failure_and_the_run_fails_at_the_end
    write "app/models/visit.rb", "BAD\n"
    write "app/views/show.html.erb", "BAD\n"
    git "add", "."
    output, status = commit

    assert_equal 1, status.exitstatus, output
    assert_match(/^FAIL\s+ruby/, output)
    assert_match(/^FAIL\s+erb/, output)
    assert_includes output, "2 of 2 failed (ruby, erb)"
    assert_includes output, "stage the fixes, and commit again"
  end

  def test_a_failed_fail_fast_step_stops_the_run
    steps [
      { "name" => "first", "command" => "always-fails", "when" => %w[ci], "fail_fast" => true },
      { "name" => "second", "command" => "fake-lint", "when" => %w[ci] }
    ]
    output, status = run_in_repo("bin/checks", "ci")

    assert_equal 1, status.exitstatus, output
    assert_match(/^FAIL\s+first/, output)
    assert_match(/^stop\s+second\s+not run: first failed and is fail_fast/, output)
  end

  def test_a_failed_step_without_fail_fast_does_not_stop_the_run
    steps [
      { "name" => "first", "command" => "always-fails", "when" => %w[ci] },
      { "name" => "second", "command" => "fake-lint", "when" => %w[ci] }
    ]
    output, status = run_in_repo("bin/checks", "ci")

    assert_equal 1, status.exitstatus, output
    assert_match(/^pass\s+second/, output)
  end

  # --- Exit codes ---

  def test_exit_0_when_every_step_passes
    write "app/models/visit.rb", "class Visit; end\n"
    git "add", "."
    output, status = commit

    assert_equal 0, status.exitstatus, output
    assert_includes output, "bin/checks commit: 1 passed, 1 skipped."
  end

  def test_exit_2_for_an_unknown_moment
    output, status = run_in_repo("bin/checks", "deploy")

    assert_equal 2, status.exitstatus
    assert_includes output, "bin/checks commit|push|ci"
  end

  def test_exit_2_for_a_step_without_a_when_list
    steps [{ "name" => "broken", "command" => "fake-lint" }]
    output, status = run_in_repo("bin/checks", "ci")

    assert_equal 2, status.exitstatus
    assert_includes output, "step broken: `when` must be a list of moments"
  end

  def test_exit_2_for_a_harness_without_a_checks_section
    write "config/harness.yml", "limits: {}\n"
    output, status = run_in_repo("bin/checks", "ci")

    assert_equal 2, status.exitstatus, output
    assert_includes output, "config/harness.yml needs a `checks` section"
  end

  # The starter harness.yml is the list the runner reads, and its other sections, a date included,
  # do not stop bin/checks or Rails' bin/ci from reading the checks.
  def test_the_starter_harness_and_its_other_sections_are_read
    starter = YAML.safe_load_file(File.join(RUNNER, "harness.yml"), permitted_classes: [Date])
    assert_equal %w[checks limits exceptions owner_files generators], starter.keys
    assert_includes starter["owner_files"], "config/harness.yml"

    list = { "checks" => [{ "name" => "ruby", "command" => "fake-lint", "files" => ["*.rb"], "when" => %w[ci] }],
             "exceptions" => [{ "check" => "fake-lint", "subject" => "a.rb", "reason" => "kept", "added" => Date.new(2027, 1, 1) }] }
    write "config/harness.yml", list.to_yaml
    assert_includes read("config/harness.yml"), "added: 2027-01-01"
    output, status = run_in_repo("bin/checks", "ci")
    assert status.success?, output
    output, status = run_in_repo("bin/ci")
    assert status.success?, output
    assert_includes output, "ruby"
  end

  def test_the_starter_list_checks_a_changed_agent_hook_at_commit
    starter = YAML.safe_load_file(File.join(RUNNER, "harness.yml"), permitted_classes: [Date])
    patterns = starter["checks"].find { |step| step["name"] == "rubocop" }["files"]
    steps [{ "name" => "ruby", "command" => "fake-lint", "files" => patterns, "when" => %w[commit] }]
    write ".claude/hooks/pre-bash-guard.rb", "BAD\n"
    git "add", "."
    output, status = commit

    refute status.success?, output
    assert_match(/^FAIL\s+ruby/, output)
  end

  def test_exit_2_and_what_to_write_for_a_command_yaml_reads_as_a_boolean
    write "config/harness.yml", "checks:\n  - name: broken\n    command: false\n    when: [ci]\n"
    output, status = run_in_repo("bin/checks", "ci")

    assert_equal 2, status.exitstatus, output
    assert_includes output, "step broken: `command` must be text"
  end

  def test_exit_2_and_what_to_write_for_an_output_without_a_format
    steps [{ "name" => "broken", "command" => "fake-lint", "when" => %w[ci], "output" => { "args" => "--out {output}" } }]
    output, status = run_in_repo("bin/checks", "ci")

    assert_equal 2, status.exitstatus, output
    assert_includes output, "step broken: `output` needs a `format`"
    assert_includes output, "format: json"
    refute_match(/\.rb:\d+:in /, output) # a message, not a backtrace
  end

  def test_a_command_that_cannot_start_fails_its_step_with_a_log
    steps [{ "name" => "missing", "command" => "no-such-tool --x", "when" => %w[ci] }]
    output, status = run_in_repo("bin/checks", "ci")

    assert_equal 1, status.exitstatus, output
    assert_includes read("tmp/checks/missing.log"), "could not run no-such-tool --x"
  end

  # --- Output files ---

  def test_a_tool_with_a_structured_format_writes_its_report_where_the_step_says
    steps [{ "name" => "xml", "command" => "fake-lint", "when" => %w[ci],
             "output" => { "format" => "xml", "args" => "--out {output}" } }]
    output, status = run_in_repo("bin/checks", "ci")

    assert status.success?, output
    assert_match(/^pass\s+xml\s+tmp\/checks\/xml\.xml/, output)
    assert_equal %(<report files="0"/>\n), read("tmp/checks/xml.xml")
  end

  def test_a_tool_that_writes_its_report_to_standard_output_has_it_saved_to_the_report_file
    steps [{ "name" => "stdout", "command" => "fake-lint", "when" => %w[ci], "output" => { "format" => "txt" } }]
    output, status = run_in_repo("bin/checks", "ci")

    assert status.success?, output
    assert_equal "checked 0 file(s): \n", read("tmp/checks/stdout.txt")
  end

  def test_a_tool_without_a_structured_format_has_its_output_in_a_log
    steps [{ "name" => "plain", "command" => "always-fails", "when" => %w[ci] }]
    output, = run_in_repo("bin/checks", "ci")

    assert_match(/^FAIL\s+plain\s+tmp\/checks\/plain\.log/, output)
    assert_equal "failing\n", read("tmp/checks/plain.log")
  end

  def test_a_step_name_runs_only_that_step
    steps [
      { "name" => "first", "command" => "always-fails", "when" => %w[ci] },
      { "name" => "second", "command" => "fake-lint", "when" => %w[ci] }
    ]
    output, status = run_in_repo("bin/checks", "ci", "second")

    assert status.success?, output
    refute_match(/first/, output)
  end

  # --- Rails' bin/ci reads the same list ---

  def test_bin_ci_runs_each_ci_step_through_the_runner_and_fails_at_the_end
    steps [
      { "name" => "first", "command" => "always-fails", "when" => %w[ci] },
      { "name" => "second", "command" => "fake-lint", "when" => %w[ci],
        "output" => { "format" => "xml", "args" => "--out {output}" } },
      { "name" => "commit-only", "command" => "fake-lint", "when" => %w[commit] }
    ]
    output, status = run_in_repo("bin/ci")

    assert_equal 1, status.exitstatus, output
    assert_match(/^FAIL\s+first\s+tmp\/checks\/first\.log/, output)
    assert_match(/^pass\s+second\s+tmp\/checks\/second\.xml/, output)
    refute_match(/commit-only/, output)
    assert_includes output, "Continuous Integration failed"
  end

  def test_bin_ci_stops_after_a_failed_fail_fast_step
    steps [
      { "name" => "first", "command" => "always-fails", "when" => %w[ci], "fail_fast" => true },
      { "name" => "second", "command" => "fake-lint", "when" => %w[ci] }
    ]
    output, status = run_in_repo("bin/ci")

    assert_equal 1, status.exitstatus, output
    assert_match(/^FAIL\s+first/, output)
    refute_match(/second/, output)
  end

  def test_bin_ci_group_runs_only_the_steps_of_that_group
    steps [
      { "name" => "lint", "command" => "fake-lint", "when" => %w[ci] },
      { "name" => "unit", "command" => "fake-lint", "when" => %w[ci], "group" => "tests" },
      { "name" => "broken", "command" => "always-fails", "when" => %w[ci], "group" => "slow" }
    ]
    tests, tests_status = run_in_repo("bin/ci", "--group", "tests")
    checks, checks_status = run_in_repo("bin/ci", "--group", "checks")
    all, all_status = run_in_repo("bin/ci")

    assert tests_status.success?, tests
    assert_match(/^pass\s+unit/, tests)
    refute_match(/lint|broken/, tests)
    assert checks_status.success?, checks
    assert_match(/^pass\s+lint/, checks)
    refute_match(/unit|broken/, checks)
    assert_equal 1, all_status.exitstatus, all
    assert_match(/^pass\s+lint.*^pass\s+unit.*^FAIL\s+broken/m, all)
  end

  def test_bin_ci_refuses_a_group_the_list_does_not_name
    output, status = run_in_repo("bin/ci", "--group", "nope")

    assert_equal 1, status.exitstatus, output
    assert_includes output, "The groups: checks."
  end

  def test_bin_ci_runs_a_passing_fail_fast_step_and_goes_on_after_an_earlier_failure
    steps [
      { "name" => "first", "command" => "always-fails", "when" => %w[ci] },
      { "name" => "second", "command" => "fake-lint", "when" => %w[ci], "fail_fast" => true },
      { "name" => "third", "command" => "fake-lint", "when" => %w[ci] }
    ]
    output, status = run_in_repo("bin/ci")

    assert_equal 1, status.exitstatus, output
    assert_match(/^pass\s+third/, output)
  end

  def test_bin_ci_passes_when_every_step_passes
    output, status = run_in_repo("bin/ci")

    assert status.success?, output
    assert_includes output, "Continuous Integration passed"
  end

  # --- Commit, push and CI read the same file ---

  def test_commit_push_and_ci_each_run_the_steps_listed_for_them
    steps [
      { "name" => "everywhere", "command" => "fake-lint", "when" => %w[commit push ci] },
      { "name" => "ci-only", "command" => "fake-lint", "when" => %w[ci] }
    ]
    git "commit", "-q", "--no-verify", "-am", "new steps"
    with_remote
    write "README.md", "changed\n"
    git "add", "."

    commit_output, = commit
    push_output, = run_in_repo("git", "push", "origin", "feature")
    ci_output, = run_in_repo("bin/ci")

    [commit_output, push_output, ci_output].each { |out| assert_match(/^pass\s+everywhere/, out) }
    refute_match(/ci-only/, commit_output)
    refute_match(/ci-only/, push_output)
    assert_match(/^pass\s+ci-only/, ci_output)
  end

  def test_a_push_checks_the_pushed_commits_even_when_the_commit_hook_was_skipped
    with_remote
    write "app/views/show.html.erb", "BAD\n"
    git "add", "."
    git "commit", "-q", "--no-verify", "-m", "skip the commit hook, as a rebase would"
    output, status = run_in_repo("git", "push", "origin", "feature")

    refute status.success?, "the push should be refused"
    assert_match(/^FAIL\s+erb/, output)
    assert_includes output, "commit the fixes, then push again"
  end

  def test_a_push_is_compared_with_the_remotes_default_branch
    with_remote
    git "checkout", "-q", "-b", "trunk", "main"
    write "app/views/old.html.erb", "BAD\n"
    git "add", "."
    git "commit", "-q", "--no-verify", "-m", "already on the default branch, not part of this push"
    git "push", "-q", "--no-verify", "origin", "trunk"
    git "symbolic-ref", "refs/remotes/origin/HEAD", "refs/remotes/origin/trunk"
    git "checkout", "-q", "-b", "topic"
    write "app/models/visit.rb", "class Visit; end\n"
    git "add", "."
    git "commit", "-q", "--no-verify", "-m", "change"
    output, status = run_in_repo("git", "push", "origin", "topic")

    assert status.success?, output
    assert_match(/^skip\s+erb/, output)
  end

  def test_a_push_without_a_known_default_branch_says_how_to_set_it
    remote = File.join(@dir, "remote.git")
    system("git", "init", "-q", "--bare", remote, exception: true)
    git "remote", "add", "origin", remote
    git "push", "-q", "--no-verify", "origin", "main:trunk"
    write "app/models/visit.rb", "class Visit; end\n"
    git "add", "."
    git "commit", "-q", "--no-verify", "-m", "change"
    output, status = run_in_repo("git", "push", "origin", "main:feature")

    refute status.success?, "the push should be refused"
    assert_includes output, "git remote set-head origin --auto"
  end

  def test_a_commit_without_the_list_says_how_to_fix_it
    git "rm", "-q", "--cached", "config/harness.yml"
    git "commit", "-q", "--no-verify", "-m", "the list is not committed yet"
    write "app/models/visit.rb", "class Visit; end\n"
    git "add", "app"
    output, status = commit

    refute status.success?, "the commit should be refused"
    assert_includes output, "Stage it with the commit (git add config/harness.yml)"
  end

  def test_an_unstaged_edit_does_not_decide_the_commit
    write "app/models/visit.rb", "class Visit; end\n"
    git "add", "."
    write "app/models/visit.rb", "BAD\n"
    output, status = commit

    assert status.success?, output
  end

  private

  def steps(list)
    write "config/harness.yml", { "checks" => list }.to_yaml
  end

  def add_step(step)
    steps(YAML.safe_load_file(File.join(@repo, "config/harness.yml"))["checks"] + [step])
  end

  def with_remote
    remote = File.join(@dir, "remote.git")
    system("git", "init", "-q", "--bare", remote, exception: true)
    git "remote", "add", "origin", remote
    git "push", "-q", "--no-verify", "origin", "main" # set up the remote; the hook needs origin/main
    git "checkout", "-q", "-b", "feature"
  end

  def executable(path, text)
    File.write(path, text)
    File.chmod(0o755, path)
  end

  def write(relative, text)
    path = File.join(@repo, relative)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  def read(relative) = File.read(File.join(@repo, relative))

  def commit = run_in_repo("git", "commit", "-m", "change")

  def git(*args)
    output, status = run_in_repo("git", *args)
    raise "git #{args.join(" ")} failed: #{output}" unless status.success?
  end

  def run_in_repo(*command)
    env = { "PATH" => "#{@bin}:#{ENV.fetch("PATH")}", "GIT_CONFIG_GLOBAL" => File::NULL }
    output, status = Open3.capture2e(env, *command, chdir: @repo)
    [output.force_encoding(Encoding::UTF_8), status]
  end
end

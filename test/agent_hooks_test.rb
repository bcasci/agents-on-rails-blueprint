# frozen_string_literal: true

# Tests for two starter agent hooks in examples/agent-hooks/: the one that refuses unsafe commands and the
# one that refuses a hand-written file a generator should make. Each hook runs the way Claude Code runs
# it: with the command from its settings.json, and the tool's JSON on standard input. Needs git and Ruby.
#
# Run: ruby test/agent_hooks_test.rb

require "minitest/autorun"
require "fileutils"
require "json"
require "open3"
require "tmpdir"
require "yaml"

class AgentHookTest < Minitest::Test
  HOOKS = File.expand_path("../examples/agent-hooks", __dir__)

  # A throwaway repo with the hook where its settings.json expects it.
  def setup
    @dir = File.realpath(Dir.mktmpdir("agent-hooks"))
    @repo = File.join(@dir, "repo")
    FileUtils.mkdir_p(File.join(@repo, ".claude/hooks"))
    FileUtils.cp(File.join(HOOKS, folder, script), File.join(@repo, ".claude/hooks"))
    system("git", "init", "--quiet", @repo, exception: true)
    settings = JSON.parse(File.read(File.join(HOOKS, folder, "settings.json")))
    @command = settings.dig("hooks", "PreToolUse", 0, "hooks", 0, "command")
  end

  def teardown = FileUtils.rm_rf(@dir)

  # Returns the message on standard error, and the exit status.
  def run_hook(stdin)
    stdin = JSON.generate(stdin) unless stdin.is_a?(String)
    _out, error, status = Open3.capture3({"CLAUDE_PROJECT_DIR" => @repo, "LC_ALL" => "C"}, "bash", "-c", @command, stdin_data: stdin, chdir: @repo)
    [error, status.exitstatus]
  end

  def write(path, text)
    file = File.join(@repo, path)
    FileUtils.mkdir_p(File.dirname(file))
    File.write(file, text)
  end
end

class RefuseUnsafeCommandsTest < AgentHookTest
  def folder = "refuse-unsafe-commands"

  def script = "pre-bash-guard.rb"

  CASES = YAML.load_file(File.join(HOOKS, "refuse-unsafe-commands/cases.yml")).fetch("cases")

  CASES.each do |example|
    define_method("test_case_#{example["name"].gsub(/\W+/, "_")}") do
      error, status = run_command(example.dig("input", "command"))
      if example.dig("expected", "decision") == "refuse"
        assert_equal 2, status
        assert_includes error, example.dig("expected", "message")
      else
        assert_equal ["", 0], [error, status]
      end
    end
  end

  def test_reads_a_command_with_characters_beyond_ascii
    assert_equal ["", 0], run_command("git commit -m 'Café'")
  end

  def test_refuses_when_it_cannot_read_its_input
    assert_equal 2, run_hook("not json").last
  end

  def test_the_commented_example_works_once_it_is_turned_on
    assert_equal 0, run_command("bin/rails db:drop").last

    hook = File.join(@repo, ".claude/hooks", script)
    text = File.read(hook, encoding: "UTF-8")
    example = text[/^    # if words\.first.*?^    # end$/m]
    File.write(hook, text.sub(example) { example.gsub(/^    # /, "    ") })

    error, status = run_command("cd app && RAILS_ENV=test bin/rails db:drop")
    assert_equal 2, status
    assert_includes error, "database-guard: agents may not delete the database"
    assert_equal 0, run_command("bin/rails db:migrate").last
  end

  def run_command(command) = run_hook({tool_name: "Bash", tool_input: {command: command}})
end

class NewFilesFromGeneratorsTest < AgentHookTest
  def folder = "new-files-from-generators"

  def script = "pre-write-generators.rb"

  HARNESS = <<~YAML
    generators:
      - name: model
        paths: ["app/models/**/*.rb"]
        generator: bin/rails generate custom:model <Name> <field:type ...>
        why: It cites the rules a model must follow.
  YAML

  def setup
    super
    write("config/harness.yml", HARNESS)
  end

  def test_refuses_a_new_file_on_the_list_and_names_the_generator_and_the_reason
    ["app/models/order.rb", "app/models/billing/order.rb", File.join(@repo, "app/models/order.rb")].each do |path|
      error, status = write_file(path)

      assert_equal 2, status, path
      assert_includes error, "Run: bin/rails generate custom:model <Name> <field:type ...>"
      assert_includes error, "Why: It cites the rules a model must follow."
    end
  end

  def test_passes_a_file_that_exists
    write("app/models/order.rb", "")

    assert_equal ["", 0], write_file("app/models/order.rb")
  end

  def test_passes_a_new_file_that_matches_nothing_or_is_outside_the_repo
    assert_equal ["", 0], write_file("app/jobs/order_job.rb")
    assert_equal ["", 0], write_file(File.join(@dir, "app/models/order.rb"))
  end

  def test_reads_a_file_with_characters_beyond_ascii
    input = {tool_name: "Write", tool_input: {file_path: "app/jobs/order_job.rb", content: "# Café"}, cwd: @repo}

    assert_equal ["", 0], run_hook(input)
  end

  def test_refuses_a_new_file_in_another_worktree_of_the_repo
    system("git", "-C", @repo, "-c", "user.name=T", "-c", "user.email=t@example.com", "add", ".", exception: true)
    system("git", "-C", @repo, "-c", "user.name=T", "-c", "user.email=t@example.com", "commit", "-qm", "x", exception: true)
    system("git", "-C", @repo, "worktree", "add", "--quiet", File.join(@dir, "tree"), exception: true, err: File::NULL)

    assert_equal 2, write_file(File.join(@dir, "tree/app/models/order.rb")).last
  end

  def test_a_harness_file_with_no_generators_section_lists_nothing
    write("config/harness.yml", "checks: []\n")

    assert_equal ["", 0], write_file("app/models/order.rb")
  end

  def test_refuses_every_new_file_and_says_why_when_the_list_cannot_be_read
    {
      "generators: [" => "SyntaxError",
      "generators: model" => "not a list",
      "generators: [{name: model}]" => "needs name, paths, generator, why",
      "" => "not a list of sections"
    }.each do |text, reason|
      write("config/harness.yml", text)
      error, status = write_file("app/jobs/order_job.rb")

      assert_equal 2, status, text
      assert_includes error, reason
    end
  end

  def test_when_the_list_is_missing_only_the_list_itself_may_be_written
    FileUtils.rm(File.join(@repo, "config/harness.yml"))

    assert_equal 2, write_file("app/jobs/order_job.rb").last
    assert_equal 0, write_file("config/harness.yml").last
  end

  def test_refuses_when_it_cannot_read_its_input
    assert_equal 2, run_hook("not json").last
    assert_equal 2, run_hook({tool_input: {}}).last
  end

  def write_file(path) = run_hook({tool_name: "Write", tool_input: {file_path: path}, cwd: @repo})
end

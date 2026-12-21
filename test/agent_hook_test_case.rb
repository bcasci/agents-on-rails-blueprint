# frozen_string_literal: true

# What the tests of the starter agent hooks share: a throwaway git repo with the hook in it, and a way
# to run the hook as Claude Code does, with the command from the example's settings.json and the tool's
# JSON on standard input. The tests need git, bash and Ruby.

require "minitest/autorun"
require "fileutils"
require "json"
require "open3"
require "tmpdir"
require "yaml"

# The files the tests read hold characters such as "—", whatever language the machine is set to.
Encoding.default_external = Encoding::UTF_8

class AgentHookTestCase < Minitest::Test
  EXAMPLES = File.expand_path("../examples/agent-hooks", __dir__)
  BRANCH = "my-branch"
  CHANGE_FOLDER = "tmp/changes/#{BRANCH}"

  def setup
    @dir = File.realpath(Dir.mktmpdir("agent-hook"))
    @repo = File.join(@dir, "repo")
    FileUtils.mkdir_p(@repo)
    git "init", "-q", "-b", "main"
    git "config", "user.email", "test@example.com"
    git "config", "user.name", "Test"
    write ".gitignore", "/tmp/\n"
    install_hook
    commit_all
    git "checkout", "-q", "-b", BRANCH
  end

  def teardown
    FileUtils.remove_entry(@dir)
  end

  # Subclasses name the example folder, the hook file and its Claude Code event.
  def install_hook(source = File.read(File.join(EXAMPLES, self.class::FOLDER, self.class::HOOK)))
    path = write(".claude/hooks/#{self.class::HOOK}", source)
    FileUtils.chmod(0o755, path)
  end

  def self.cases = YAML.load_file(File.join(EXAMPLES, self::FOLDER, "cases.yml")).fetch("cases")

  def registration
    settings = JSON.parse(File.read(File.join(EXAMPLES, self.class::FOLDER, "settings.json")))
    settings.dig("hooks", self.class::EVENT, 0)
  end

  # LC_ALL=C, because a hook can start with no language set.
  def run_hook(stdin, env = {})
    env = {"CLAUDE_PROJECT_DIR" => @repo, "LC_ALL" => "C"}.merge(env)
    stdin = JSON.generate(stdin) unless stdin.is_a?(String)
    _out, error, status = Open3.capture3(env, "bash", "-c", registration.dig("hooks", 0, "command"),
      stdin_data: stdin, chdir: @dir)
    [status.exitstatus, error.force_encoding("UTF-8")]
  end

  def assert_allowed(result) = assert_equal([0, ""], result)

  def assert_refused(result, message)
    code, error = result
    assert_equal 2, code, "expected a refusal, got exit #{code}: #{error}"
    assert_includes error, message
  end

  def write(relative, content)
    path = File.expand_path(relative, @repo)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, content)
    path
  end

  def commit_all
    git "add", "-A"
    git "commit", "-q", "--allow-empty", "-m", "A commit"
  end

  def git(*arguments)
    out, status = Open3.capture2e("git", *arguments, chdir: @repo)
    assert status.success?, "git #{arguments.join(" ")} failed: #{out}"
    out.strip
  end
end

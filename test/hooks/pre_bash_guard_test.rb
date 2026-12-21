require "test_helper"
require "json"
require "open3"
require "yaml"

# Runs every case in pre_bash_guard_cases.yml through the hook, the way Claude Code runs it: the
# PreToolUse command from .claude/settings.json, with the tool's JSON on standard input.
class PreBashGuardTest < ActiveSupport::TestCase
  CASES = YAML.load_file(File.expand_path("pre_bash_guard_cases.yml", __dir__)).fetch("cases")
  SETTINGS = JSON.parse(Rails.root.join(".claude/settings.json").read)
  HOOK = SETTINGS.dig("hooks", "PreToolUse").find { |entry| entry["matcher"] == "Bash" }
    .dig("hooks", 0, "command")

  def run_hook(stdin)
    Open3.capture3({"CLAUDE_PROJECT_DIR" => Rails.root.to_s}, "bash", "-c", HOOK, stdin_data: stdin)
  end

  def bash_input(command)
    JSON.generate(tool_name: "Bash", tool_input: {command: command}, hook_event_name: "PreToolUse")
  end

  CASES.each do |example|
    test "#{example.fetch("name")}: #{example.dig("expected", "decision")}" do
      stdout, stderr, status = run_hook(bash_input(example.dig("input", "command")))
      if example.dig("expected", "decision") == "refuse"
        assert_equal 2, status.exitstatus, "expected a refusal of: #{example.dig("input", "command")}"
        assert_includes stderr, example.dig("expected", "message")
        assert_match(/Matched: `.+`/, stderr)
      else
        assert_equal 0, status.exitstatus, "expected no refusal, got: #{stderr}"
        assert_empty stdout + stderr
      end
    end
  end

  test "input that is not JSON is refused, not let through" do
    _stdout, stderr, status = run_hook("not json")
    assert_equal 2, status.exitstatus
    assert_includes stderr, "could not check this command"
  end

  test "input with no command is refused" do
    _stdout, stderr, status = run_hook(JSON.generate(tool_name: "Bash", tool_input: {}))
    assert_equal 2, status.exitstatus
    assert_includes stderr, "no tool_input.command"
  end
end

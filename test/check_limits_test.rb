# frozen_string_literal: true

# Tests for the starter examples/git-hooks/numbers-only-improve/check-limits: every case of cases.yml against
# its rule, and the whole script in a throwaway repo with a main branch to compare with.
#
# Run: ruby test/check_limits_test.rb

require "minitest/autorun"
require "fileutils"
require "open3"
require "tmpdir"
require "yaml"

STARTER = File.expand_path("../examples/git-hooks/numbers-only-improve", __dir__)
load File.join(STARTER, "check-limits")

class OnlyImproveCasesTest < Minitest::Test
  CASES = YAML.safe_load_file(File.join(STARTER, "cases.yml")).fetch("cases")

  CASES.each do |example|
    define_method("test_case: #{example["name"]}") do
      input = example["input"].transform_keys(&:to_sym)
      messages = input.key?(:better) ? [OnlyImprove.limit_problem(**input)].compact : OnlyImprove.recorded_problems(**input)

      expected = example["expected"]
      assert_equal((expected["decision"] == "pass") ? [] : [expected["message"]], messages)
    end
  end

  def test_all_17_cases_are_here
    assert_equal 17, CASES.size
  end
end

class CheckLimitsTest < Minitest::Test
  def setup
    @dir = Dir.mktmpdir("limits")
    @origin = File.join(@dir, "origin")
    write "bin/check-limits", File.read(File.join(STARTER, "check-limits"), encoding: "UTF-8")
    FileUtils.chmod(0o755, File.join(@origin, "bin/check-limits"))
    write "app/models/order.rb", "# A comment\n\nclass Order\nend\n"
    write "test/models/order_test.rb", "one\ntwo\nthree\n"
    limit 1.5
    git @origin, "init", "-q", "-b", "main"
    git @origin, "add", "."
    git @origin, "-c", "user.name=t", "-c", "user.email=t@example.com", "commit", "-q", "-m", "start"
    git @dir, "clone", "-q", @origin, "repo"
    @repo = File.join(@dir, "repo")
  end

  def teardown = FileUtils.rm_rf(@dir)

  def test_a_number_within_its_limit_passes
    output, status = check

    assert status.success?, output
    assert_includes output, "test_ratio: 1.5, limit 1.5"
  end

  def test_a_change_that_makes_the_number_worse_fails_with_the_number_the_limit_and_what_to_do
    write "test/models/order_test.rb", "one\ntwo\nthree\nfour\n"
    output, status = check

    assert_equal 1, status.exitstatus
    assert_equal "Lines of test per line of code is 2.0, over its limit of 1.5 (limits.test_ratio in config/harness.yml). " \
                 "Bring the number down; do not change the limit.\n", output
  end

  def test_a_change_that_loosens_the_limit_fails
    limit 3.0
    output, status = check

    assert_equal 1, status.exitstatus
    assert_includes output, "raises the limit of lines of test per line of code from 1.5 to 3.0"
    assert_includes output, "Only the owner may loosen a limit"
  end

  # Turning the direction around must not turn a looser limit into a tighter one.
  def test_a_change_of_direction_does_not_loosen_the_limit
    write "config/harness.yml", { "limits" => { "test_ratio" => { "value" => 3.0, "better" => "higher" } } }.to_yaml

    assert_includes check.first, "raises the limit"
  end

  def test_a_change_that_removes_the_limit_fails
    write "config/harness.yml", "limits: {}\n"
    output, status = check

    assert_equal 1, status.exitstatus
    assert_includes output, "removes the limit of lines of test per line of code, 1.5"
  end

  def test_a_better_number_passes_and_suggests_a_tighter_limit
    write "test/models/order_test.rb", "one\n"
    output, status = check

    assert status.success?, output
    assert_includes output, "you may propose 0.5 as the new limit"
  end

  def test_a_new_limit_passes_and_a_limit_measured_elsewhere_is_not_an_error
    write "config/harness.yml", { "limits" => { "test_ratio" => { "value" => 1.5, "better" => "lower" },
                                                "slow_test_seconds" => { "value" => 1, "better" => "lower" } } }.to_yaml
    output, status = check

    assert status.success?, output
    assert_includes output, "slow_test_seconds: not measured here, limit 1"
  end

  def test_a_change_that_adds_a_recorded_problem_fails
    write ".rubocop_todo.yml", { "Style/Example" => { "Exclude" => ["app/models/order.rb"] } }.to_yaml
    output, status = check

    assert_equal 1, status.exitstatus
    assert_includes output, "The change adds app/models/order.rb: Style/Example to the recorded existing problems."
  end

  private

  # Files go to the main branch until it is cloned, and to the clone, the change being checked, after that.
  def write(path, text)
    file = File.join(@repo || @origin, path)
    FileUtils.mkdir_p(File.dirname(file))
    File.write(file, text)
  end

  def limit(value) = write("config/harness.yml", { "limits" => { "test_ratio" => { "value" => value, "better" => "lower" } } }.to_yaml)

  def check = Open3.capture2e(File.join(@repo, "bin/check-limits"))

  def git(dir, *args) = system("git", *args, chdir: dir, exception: true)
end

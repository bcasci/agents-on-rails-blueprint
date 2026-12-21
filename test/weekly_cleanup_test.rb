# frozen_string_literal: true

# Tests for the starter weekly cleanup job: the measuring script and the workflow in
# examples/ci-and-pull-request/weekly-cleanup/. Each test builds a throwaway repo whose bin/rails prints
# the times of a few tests, answers for GitHub from a stand-in, and runs the script.
#
# Run: ruby test/weekly_cleanup_test.rb     (needs jq)

require "minitest/autorun"
require "date"
require "yaml"
require_relative "support/fake_github"

class WeeklyCleanupTest < Minitest::Test
  STARTER = File.expand_path("../examples/ci-and-pull-request/weekly-cleanup", __dir__)
  WORKFLOW = File.read(File.join(STARTER, "weekly-cleanup.yml"), encoding: "UTF-8")
  ISSUES = "repos/me/app/issues"
  SLOW = "OrderTest#test_a_slow_one"

  def setup
    @github = FakeGitHub.new
    @repo = Dir.mktmpdir("weekly")
    %w[bin config].each { |folder| FileUtils.mkdir_p(File.join(@repo, folder)) }
    FileUtils.cp(File.join(STARTER, "weekly-cleanup"), File.join(@repo, "bin/weekly-cleanup"))
    tests({ "OrderTest#test_a_fast_one" => 0.01, SLOW => 2.5 })
    harness
    open_issues
  end

  def teardown
    @github.remove
    FileUtils.rm_rf(@repo)
  end

  # --- What counts as a finding ---

  def test_a_test_slower_than_the_limit_is_a_finding_and_the_job_does_not_fail
    output, status = run_script

    assert status.success?, output
    assert_equal [{ "check" => "slow-test", "subject" => SLOW, "detail" => "took 2.5 seconds; the limit is 1.0" }], findings
    assert_empty @github.writes, "without --issue nothing is written to GitHub"
  end

  def test_the_limit_comes_from_the_harness_file
    harness "limits" => { "slow_test_seconds" => { "value" => 2.5, "better" => "lower" } }
    run_script

    assert_empty findings
  end

  def test_an_exception_hides_its_finding_through_its_end_date
    [Time.now.utc.to_date, Time.now.utc.to_date + 30].each do |date|
      harness "exceptions" => [exception(date)]
      run_script

      assert_empty findings
    end
  end

  def test_an_exception_past_its_end_date_is_a_finding_and_hides_nothing
    harness "exceptions" => [exception(Time.now.utc.to_date - 1)]
    run_script

    assert_equal ["slow-test", "expired-exception"], findings.map { |finding| finding["check"] }
    assert_includes findings.last["detail"], "ended on #{Time.now.utc.to_date - 1}"
  end

  def test_an_exception_for_another_test_or_check_hides_nothing
    harness "exceptions" => [exception(Time.now.utc.to_date + 1).merge("subject" => "OtherTest#test_x"),
                             exception(Time.now.utc.to_date + 1).merge("check" => "long-file")]
    run_script

    assert_equal [SLOW], findings.map { |finding| finding["subject"] }
  end

  def test_an_exception_without_an_end_date_is_a_finding
    harness "exceptions" => [exception(nil)]
    run_script

    assert_includes findings.last["detail"], "has no end date"
  end

  def test_a_failing_test_does_not_fail_the_job
    tests({ SLOW => 2.5 }, exit_code: 1)
    output, status = run_script

    assert status.success?, output
    assert_equal 1, findings.size
  end

  def test_it_fails_and_says_why_when_it_could_not_measure
    tests({})
    output, status = run_script

    assert_equal 1, status.exitstatus
    assert_includes output, "timed no test, so nothing was measured"
  end

  # --- One issue ---

  def test_the_first_run_with_findings_opens_one_issue
    @github.answer("POST #{ISSUES}", { number: 5 })
    output, status = run_script("--issue")

    assert status.success?, output
    assert_includes output, "Opened issue #5."
    assert_equal 1, @github.writes.size
    method, path, title, body = @github.writes.first
    assert_equal ["POST", ISSUES, "title=Weekly cleanup"], [method, path, title]
    assert_includes body, "**slow-test** `#{SLOW}`: took 2.5 seconds"
  end

  def test_the_next_run_updates_the_same_issue
    open_issues issue(5)
    output, = run_script("--issue")

    assert_includes output, "Updated issue #5."
    assert_equal [["PATCH", "#{ISSUES}/5"]], @github.writes.map { |write| write.first(2) }
  end

  def test_a_clean_run_closes_the_issue
    tests({ "OrderTest#test_a_fast_one" => 0.01 })
    open_issues issue(5)
    output, = run_script("--issue")

    assert_includes output, "closed issue #5"
    assert_equal ["PATCH", "#{ISSUES}/5", "state=closed"], @github.writes.last
  end

  def test_a_clean_run_with_no_open_issue_writes_nothing
    tests({ "OrderTest#test_a_fast_one" => 0.01 })
    run_script("--issue")

    assert_empty @github.writes
  end

  def test_it_never_touches_an_issue_someone_else_wrote
    @github.answer("POST #{ISSUES}", { number: 9 })
    open_issues issue(5, login: "octocat"), issue(6, body: "a report"), issue(7, body: nil)
    output, = run_script("--issue")

    assert_includes output, "Opened issue #9."
  end

  def test_the_issue_lists_the_exceptions_that_still_hold
    tests({ SLOW => 2.5, "OrderTest#test_another" => 3.0 })
    harness "exceptions" => [exception(Time.now.utc.to_date + 9)]
    run_script("--issue")

    assert_includes @github.writes.first.last, "`#{SLOW}`, until #{Time.now.utc.to_date + 9}: It waits for a real clock."
  end

  # --- The workflow ---

  def test_the_workflow_is_told_whether_there_are_findings
    run_script
    assert_equal "tripped=true\n", File.read(File.join(@repo, "output"))
  end

  def test_the_agent_step_is_off_and_is_a_valid_workflow_when_turned_on
    refute_includes names(WORKFLOW), "Let an agent fix one finding"

    turned_on = WORKFLOW.sub(/^ *# agent: start\n(.*?)^ *# agent: end\n/m) { $1.gsub(/^(\s*)# ?/, '\1') }
    assert_equal ["Measure", "Let an agent fix one finding", "Open the pull request"], names(turned_on).last(3)
    steps(turned_on).last(2).each do |step|
      _, error, status = Open3.capture3("bash", "-n", stdin_data: step["run"])
      assert status.success?, error
    end
  end

  def test_the_second_measurement_works_when_turned_on
    path = File.join(@repo, "bin/weekly-cleanup")
    script = File.read(path, encoding: "UTF-8")
    on = script.sub("      *slow_tests\n", "").sub("# *long_files", "*long_files")
      .sub(/^  # def long_files\n.*?^  # end\n/m) { |method| method.gsub(/^  # /, "  ") }
    File.write(path, on)
    harness "limits" => { "file_lines" => { "value" => 2, "better" => "lower" } }
    FileUtils.mkdir_p(File.join(@repo, "app/models"))
    File.write(File.join(@repo, "app/models/order.rb"), "class Order\n  # a comment\nend\n")
    output, status = run_script

    assert status.success?, output
    assert_equal [{ "check" => "long-file", "subject" => "app/models/order.rb", "detail" => "has 3 lines; the limit is 2" }], findings
  end

  private

  def steps(text) = YAML.safe_load(text).fetch("jobs").fetch("cleanup").fetch("steps")

  def names(text) = steps(text).map { |step| step["name"] }

  def tests(times, exit_code: 0)
    path = File.join(@repo, "bin/rails")
    lines = times.map { |name, seconds| "#{name} = #{format("%.2f", seconds)} s = ." }
    File.write(path, "#!/usr/bin/env bash\ncat <<'OUT'\n#{lines.join("\n")}\nOUT\nexit #{exit_code}\n")
    FileUtils.chmod(0o755, path)
  end

  def harness(sections = {}) = File.write(File.join(@repo, "config/harness.yml"), { "limits" => {}, "exceptions" => [] }.merge(sections).to_yaml)

  def exception(date) = { "check" => "slow-test", "subject" => SLOW, "reason" => "It waits for a real clock.", "until" => date }

  def open_issues(*list) = @github.answer(ISSUES, list)

  def issue(number, login: "github-actions[bot]", body: "<!-- weekly-cleanup -->\nOld findings") = { number: number, user: { login: login }, body: body }

  def findings = JSON.parse(File.read(File.join(@repo, "tmp/weekly-cleanup/findings.json")))

  def run_script(*args)
    env = @github.env.merge("GITHUB_REPOSITORY" => "me/app", "GITHUB_OUTPUT" => File.join(@repo, "output"))
    Open3.capture2e(env, File.join(@repo, "bin/weekly-cleanup"), *args)
  end
end

# frozen_string_literal: true

# Tests for the starter merge script, examples/ci-and-pull-request/merge-rules/merge. Each test builds a
# throwaway repo with a main branch, answers for GitHub from a stand-in, and runs the script.
#
# Run: ruby test/merge_test.rb     (needs bash, git and jq)

require "minitest/autorun"
require_relative "support/fake_github"

class MergeTest < Minitest::Test
  EXAMPLES = File.expand_path("../examples/ci-and-pull-request", __dir__)
  SHA = "a" * 40
  PULL = "repos/me/app/pulls/7"

  def setup
    @github = FakeGitHub.new
    @dir = Dir.mktmpdir("merge")
    @repo = File.join(@dir, "repo")
    { "merge-rules/merge" => "bin/merge",
      "review-by-second-agent/count-checklist" => ".github/review/count-checklist",
      "one-command-runs-every-check/harness.yml" => "config/harness.yml" }.each do |from, to|
      FileUtils.mkdir_p(File.dirname(File.join(@repo, to)))
      FileUtils.cp(File.join(EXAMPLES, from), File.join(@repo, to))
    end
    git "init", "-q", "-b", "main"
    git "add", "."
    git "-c", "user.name=t", "-c", "user.email=t@example.com", "commit", "-q", "-m", "start"
    git "remote", "add", "origin", @repo
    pull_request
  end

  def teardown
    @github.remove
    FileUtils.rm_rf(@dir)
  end

  def test_it_merges_that_exact_commit_when_every_rule_holds
    output, status = merge

    assert status.success?, output
    assert_includes output, "merged-sha"
    assert_equal [["PUT", "#{PULL}/merge", "merge_method=squash", "sha=#{SHA}"]], @github.writes
  end

  def test_it_refuses_and_names_a_status_that_is_not_a_pass
    %w[ci review].each do |name|
      %w[failure error pending missing].each do |state|
        statuses({ "ci" => "success", "review" => "success" }.merge(name => state))

        assert_refused "status #{name} is #{state} on aaaaaaaa"
      end
    end
  end

  def test_it_names_every_status_that_is_not_a_pass
    statuses("ci" => "failure", "review" => "pending")

    assert_refused "status ci is failure on aaaaaaaa. status review is pending on aaaaaaaa."
  end

  def test_it_refuses_a_change_to_an_owner_file_and_names_the_file
    ["config/harness.yml", "AGENTS.md", "app/models/AGENTS.md", ".githooks/pre-commit", "bin/merge",
     ".github/workflows/review.yml"].each do |file|
      files({ filename: "app/models/order.rb" }, { filename: file })

      assert_refused "changes rule files (#{file})"
    end
  end

  def test_it_refuses_a_renamed_owner_file
    files({ filename: "docs/old.md", previous_filename: "REVIEW.md" })

    assert_refused "changes rule files (REVIEW.md)"
  end

  # The list is read from the main branch, so a branch cannot take a file off it.
  def test_a_shorter_list_in_the_branch_changes_nothing
    File.write(File.join(@repo, "config/harness.yml"), "owner_files: []\n")
    files({ filename: "REVIEW.md" })

    assert_refused "changes rule files (REVIEW.md)"
  end

  def test_it_refuses_the_owner_label
    pull_request(labels: [{ name: "owner-merges" }])

    assert_refused "has the label owner-merges"
  end

  def test_it_refuses_when_github_leaves_out_a_changed_file
    pull_request(changed_files: 2)

    assert_refused "did not list every changed file"
  end

  def test_it_refuses_an_unfinished_checklist
    pull_request(body: "<!-- checklist:start -->\n- [ ] Sorts\n<!-- checklist:end -->")

    assert_refused "the acceptance checklist is not finished: 1 line(s) not ticked"
  end

  def test_a_dependabot_pull_request_needs_no_checklist_but_needs_its_statuses
    pull_request(body: "Bumps rails.", user: { login: "dependabot[bot]" })
    statuses("ci" => "success")
    assert_refused "status review is missing"

    statuses("ci" => "success", "review" => "success")
    output, status = merge
    assert status.success?, output
  end

  def test_it_refuses_a_branch_behind_its_base
    @github.answer("repos/me/app/compare/main...#{SHA}", { behind_by: 3 })

    assert_refused "3 commits behind main"
  end

  def test_it_refuses_a_commit_that_is_not_the_latest
    pull_request(head: { sha: "b" * 40 })

    assert_refused "aaaaaaaa is not the latest commit of pull request 7; bbbbbbbb is"
  end

  def test_it_refuses_a_closed_pull_request
    pull_request(state: "closed")

    assert_refused "pull request 7 is not open"
  end

  def test_it_says_how_to_call_it
    output, status = run_merge("7", "abc")

    assert_equal 2, status.exitstatus
    assert_includes output, "usage: bin/merge"
  end

  private

  # A pull request that may merge. Each test changes the one thing it is about.
  def pull_request(**changes)
    @github.answer(PULL, { state: "open", head: { sha: SHA }, base: { ref: "main" }, labels: [], changed_files: 1,
                           user: { login: "octocat" },
                           body: "<!-- checklist:start -->\n- [x] Sorts\n<!-- checklist:end -->" }.merge(changes))
    files({ filename: "app/models/order.rb" }) unless changes.any?
    statuses("ci" => "success", "review" => "success") unless changes.any?
    @github.answer("repos/me/app/compare/main...#{SHA}", { behind_by: 0 })
    @github.answer("PUT #{PULL}/merge", { sha: "merged-sha" })
  end

  def files(*list) = @github.answer("#{PULL}/files", list)

  def statuses(states)
    present = states.reject { |_, state| state == "missing" }
    @github.answer("repos/me/app/commits/#{SHA}/status", { statuses: present.map { |name, state| { context: name, state: state } } })
  end

  def merge = run_merge("7", SHA)

  def run_merge(*args) = Open3.capture2e(@github.env.merge("REPO" => "me/app"), "bin/merge", *args, chdir: @repo)

  def assert_refused(reason)
    output, status = merge

    assert_equal 1, status.exitstatus, output
    assert_includes output, "merge refused: "
    assert_includes output, reason
    assert_empty @github.writes, "a refused pull request must not merge"
  end

  def git(*args) = system("git", *args, chdir: @repo, exception: true)
end

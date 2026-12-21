# frozen_string_literal: true

# Tests of the starter hook in examples/agent-hooks/cannot-stop-until-done/: as shipped, with `done?`
# returning true; with `done?` returning false; and with its commented examples uncommented, where
# every case of cases.yml runs. A fake `gh` stands in for GitHub.
#
# Run: ruby test/stop_hook_test.rb

require_relative "agent_hook_test_case"

class StopHookTest < AgentHookTestCase
  FOLDER = "cannot-stop-until-done"
  HOOK = "stop-until-done.rb"
  EVENT = "Stop"
  CHECKLIST = "#{CHANGE_FOLDER}/checklist.md"
  SOURCE = File.read(File.join(EXAMPLES, FOLDER, HOOK))
  # One commented example: its title line, then lines of commented code up to an empty line.
  EXAMPLE = /^    # Example: .*\n((?:    # .*\n)+)/

  # --- As shipped ---------------------------------------------------------------------------------

  def test_as_shipped_the_agent_may_stop
    write CHECKLIST, "- [ ] The page lists the customers\n"
    write "app/models/customer.rb", "unfinished"
    assert_allowed try_to_finish
  end

  def test_it_allows_the_stop_when_it_cannot_read_its_input
    done_returns "false"
    write CHECKLIST, ""
    ["not json", "[]", ""].each do |input|
      code, error = run_hook(input)
      assert_equal 1, code
      assert_includes error, "let the agent stop"
    end
  end

  def test_it_allows_the_stop_when_the_hook_itself_crashes
    write CHECKLIST, ""
    done_returns "raise(NotImplementedError)"
    assert_equal 1, try_to_finish.first
    install_hook "#!/usr/bin/env ruby\ndef broken(\n"
    refute_equal 2, try_to_finish.first
  end

  # --- done? returns false ------------------------------------------------------------------------

  def test_unfinished_work_sends_the_agent_back_with_what_is_unfinished
    done_returns 'unfinished("Run the seeds.")'
    write CHECKLIST, ""
    code, message = try_to_finish
    assert_equal 2, code
    assert_equal "Run the seeds.", message.lines.first.chomp
    assert_includes message, "#{CHANGE_FOLDER}/blocker.md"
  end

  def test_a_plain_false_still_sends_the_agent_back
    done_returns "false"
    write CHECKLIST, ""
    assert_refused try_to_finish, "The change is not done."
  end

  def test_the_fourth_try_in_a_row_may_stop
    done_returns 'unfinished("Run the seeds.")'
    write CHECKLIST, ""
    assert_refused try_to_finish, "Run the seeds."
    assert_refused try_to_finish(stop_hook_active: true), "Run the seeds."
    assert_refused try_to_finish(stop_hook_active: true), "Stuck: this step was refused three times"
    assert_allowed try_to_finish(stop_hook_active: true)
  end

  def test_a_new_commit_starts_the_count_again
    done_returns 'unfinished("Run the seeds.")'
    write CHECKLIST, ""
    4.times { try_to_finish(stop_hook_active: true) }
    commit_all
    assert_refused try_to_finish(stop_hook_active: true), "Run the seeds."
  end

  def test_without_a_checklist_no_change_is_in_progress
    done_returns "false"
    assert_allowed try_to_finish
  end

  def test_a_server_the_agent_left_running_is_no_reason_to_stop
    done_returns "false"
    write CHECKLIST, ""
    assert_refused try_to_finish(background_tasks: [{type: "shell", command: "bin/dev"}]), "The change is not done."
    assert_allowed try_to_finish(background_tasks: [{type: "shell", command: "bin/rails test"}])
  end

  # --- The commented examples, uncommented --------------------------------------------------------

  def test_the_commented_checklist_check
    uncomment(/acceptance checklist is ticked/)
    write CHECKLIST, <<~LIST
      - [x] The page lists the customers — test/controllers/customers_controller_test.rb "lists the customers"
      - [ ] A customer with no order shows "No orders yet"
    LIST
    assert_refused try_to_finish, "The acceptance checklist is not finished: 1 unticked line."

    write CHECKLIST, "- [x] The page lists the customers\n"
    assert_refused try_to_finish, 'no proof after a dash (—) in "- [x] The page lists the customers"'

    write CHECKLIST, File.read(File.join(EXAMPLES, "acceptance-checklist-first/acceptance-checklist.example.md"))
    assert_allowed try_to_finish
  end

  def test_all_three_examples_are_found
    assert_equal 3, SOURCE.scan(EXAMPLE).size
  end

  cases.each do |example|
    define_method("test_case: #{example.fetch("name")}") do
      input, expected = example.values_at("input", "expected")
      uncomment(//)
      commit_all
      prepare(input)
      tasks = input["other_work_running"] ? [{type: "subagent", status: "running"}] : []
      result = try_to_finish(stop_hook_active: input.fetch("continuing_after_refusal", false), background_tasks: tasks)
      if expected["decision"] == "refuse"
        assert_refused result, expected["message"]
      else
        assert_allowed result
      end
    end
  end

  private

  # Puts the repo and the fake GitHub in the state a case describes.
  def prepare(input)
    if input["working_on_a_change"]
      counts = input.fetch("checklist", {"ticked" => 1, "unticked" => 0})
      write CHECKLIST, "- [x] A result — its proof\n" * counts["ticked"] + "- [ ] A result\n" * counts["unticked"]
    end
    write "#{CHANGE_FOLDER}/blocker.md", "The API key is missing." if input["blocker_recorded"]
    input.fetch("uncommitted_files", []).each { |file| write file, "changed" }

    head = git("rev-parse", "HEAD")
    if (previous = input["previous_refusal"])
      write "#{CHANGE_FOLDER}/last-refusal.json", JSON.generate(message: previous["message"],
        commit: previous["same_commit"] ? head : "another commit", times: previous["times"])
    end
    fake_github(input, head)
  end

  def fake_github(input, head)
    state = input.fetch("pull_request", "open")
    # "ci" is a commit status and "review" a workflow job: gh gives the two in different shapes.
    statuses = input.fetch("statuses", {"ci" => "success", "review" => "success"}).reject { |_, result| result == "missing" }
    rollup = statuses.map do |name, result|
      if name == "ci"
        {context: name, state: result.upcase}
      else
        {name: name, status: "COMPLETED", conclusion: (result == "pending") ? "" : result.upcase}
      end
    end
    answer = JSON.generate(state: state.upcase, statusCheckRollup: rollup,
      headRefOid: input.fetch("latest_commit_pushed", true) ? head : "an older commit")
    gh = write("../bin/gh", (state == "none") ? "#!/bin/sh\nexit 1\n" : "#!/bin/sh\ncat <<'JSON'\n#{answer}\nJSON\n")
    FileUtils.chmod(0o755, gh)
  end

  # Runs the hook with a `done?` whose last line is `code` instead of the stub's `true`.
  def done_returns(code)
    changed = SOURCE.sub(/^    true\n  end/, "    #{code}\n  end")
    refute_equal SOURCE, changed
    install_hook changed
  end

  def uncomment(title)
    install_hook(SOURCE.gsub(EXAMPLE) { |block| block.lines.first.match?(title) ? $1.gsub(/^    # /, "    ") : block })
  end

  def try_to_finish(stop_hook_active: false, background_tasks: [])
    run_hook({hook_event_name: "Stop", cwd: @repo, stop_hook_active: stop_hook_active, background_tasks: background_tasks},
      {"PATH" => "#{@dir}/bin:#{ENV["PATH"]}"})
  end
end

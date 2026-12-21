# frozen_string_literal: true

# Tests of the starter hook in examples/agent-hooks/acceptance-checklist-first/: every case of its
# cases.yml, and what the cases do not cover.
#
# Run: ruby test/acceptance_checklist_hook_test.rb

require_relative "agent_hook_test_case"

class AcceptanceChecklistHookTest < AgentHookTestCase
  FOLDER = "acceptance-checklist-first"
  HOOK = "pre-edit-acceptance-checklist.rb"
  EVENT = "PreToolUse"
  CHECKLIST = "#{CHANGE_FOLDER}/checklist.md"

  cases.each do |example|
    define_method("test_case: #{example.fetch("name")}") do
      input, expected = example.values_at("input", "expected")
      git "checkout", "-q", "main" unless input["change_in_progress"]
      write CHECKLIST, input["checklist"] if input["checklist"]
      cwd = @repo
      cwd = FileUtils.mkdir_p(File.join(@dir, "scratch")).first if input["in_git_repo"] == false

      # Claude Code runs the hook only for the tools its matcher names.
      result = input["tool"].match?(/\A(?:#{registration["matcher"]})\z/) ? edit(input["path"], tool: input["tool"], cwd: cwd) : [0, ""]
      if expected["decision"] == "refuse"
        assert_refused result, expected["message"].sub("<path of the checklist file>", CHECKLIST)
      else
        assert_allowed result
      end
    end
  end

  def test_the_refusal_names_the_checklist_and_shows_an_example_line
    _code, message = edit("app/models/customer.rb")
    assert_includes message, CHECKLIST
    assert_match(/^Example line: - \[ \] \S+/, message)
  end

  def test_the_filled_in_checklist_allows_the_edit
    write CHECKLIST, File.read(File.join(EXAMPLES, FOLDER, "acceptance-checklist.example.md"))
    assert_allowed edit("app/models/customer.rb")
  end

  def test_the_checklist_can_be_written_by_its_full_path
    assert_allowed edit(File.join(@repo, CHECKLIST), tool: "Write")
  end

  def test_another_file_beside_the_checklist_is_refused
    assert_refused edit("#{CHANGE_FOLDER}/notes.md"), "Write the acceptance checklist first"
  end

  def test_a_file_of_the_repo_reached_through_a_link_is_refused
    File.symlink(@repo, File.join(@dir, "link"))
    assert_refused edit(File.join(@dir, "link/app/new.rb")), "Write the acceptance checklist first"
  end

  def test_an_edit_from_a_folder_inside_the_repo_is_refused
    FileUtils.mkdir_p(File.join(@repo, "app"))
    assert_refused edit("models/customer.rb", cwd: File.join(@repo, "app")), "Write the acceptance checklist first"
  end

  def test_input_that_cannot_be_read_is_refused
    ["not json", "[]", "{}", JSON.generate(tool_input: {}, cwd: @repo)].each do |input|
      assert_refused run_hook(input), "could not check this edit"
    end
  end

  def test_a_hook_that_crashes_before_its_first_line_is_refused
    install_hook "#!/usr/bin/env ruby\ndef broken(\n"
    assert_equal 2, edit("app/models/customer.rb").first
  end

  def test_a_line_the_repo_requires_must_be_on_the_checklist
    path = File.join(@repo, ".claude/hooks", HOOK)
    install_hook File.read(path).sub('# "Tests cover each result above",', '"Tests cover each result above"')
    write CHECKLIST, "- [ ] The page lists the customers\n"
    assert_refused edit("app/models/customer.rb"), 'Add this line to the acceptance checklist in tmp/changes/my-branch/checklist.md: "- [ ] Tests cover each result above"'

    write CHECKLIST, "- [ ] The page lists the customers\n- [ ] Tests cover each result above\n"
    assert_allowed edit("app/models/customer.rb")
  end

  private

  def edit(path, tool: "Edit", cwd: @repo)
    key = (tool == "NotebookEdit") ? :notebook_path : :file_path
    run_hook({hook_event_name: "PreToolUse", tool_name: tool, cwd: cwd, tool_input: {key => path}})
  end
end

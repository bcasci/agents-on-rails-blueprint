# frozen_string_literal: true

# Tests for bin/check-blueprint. Each test copies the repo to a temporary folder, breaks one
# rule, and confirms that the self-check fails with a message naming the problem.
#
# Usage: ruby test/check_blueprint_test.rb

require "minitest/autorun"
require "fileutils"
require "open3"
require "tmpdir"

class CheckBlueprintTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def setup
    @dir = Dir.mktmpdir("blueprint")
    %w[README.md AGENTS.md CONTRIBUTING.md CHANGELOG.md VERSION LICENSE grid.yml deliverables.yml
       bin docs examples test .github].each do |entry|
      FileUtils.cp_r(File.join(ROOT, entry), @dir)
    end
  end

  def teardown
    FileUtils.rm_rf(@dir)
  end

  def run_check
    output, status = Open3.capture2e("ruby", File.join(@dir, "bin/check-blueprint"))
    [output, status.success?]
  end

  def edit(relative)
    file = File.join(@dir, relative)
    File.write(file, yield(File.read(file, encoding: "UTF-8")))
  end

  def assert_fails_with(text)
    output, success = run_check
    refute success, "expected the check to fail, got:\n#{output}"
    assert_includes output, text
  end

  def test_the_repo_as_it_is_passes
    output, success = run_check
    assert success, output
  end

  def test_a_box_missing_from_the_svg_fails
    edit("docs/grid.svg") { _1.sub('id="box-merge"', 'id="box-merged"') }
    assert_fails_with('has no group id="box-merge"')
  end

  def test_a_box_label_that_differs_from_the_svg_fails
    edit("grid.yml") { _1.sub("label: 8 · Merge", "label: 8 · Merge it") }
    assert_fails_with("box-merge shows")
  end

  def test_an_unknown_concept_in_a_box_fails
    edit("grid.yml") { _1.sub("concepts: [merge-rules]", "concepts: [merge-rule]") }
    assert_fails_with("names an unknown concept merge-rule")
  end

  def test_a_list_item_split_at_a_comma_fails
    edit("grid.yml") { _1.sub('["extra reviewers, such as a security review"]', "[extra reviewers, such as a security review]") }
    assert_fails_with('add_your_own has an item split at a comma, "such as a security review"')
  end

  def test_a_written_chapter_that_is_missing_fails
    File.delete(File.join(@dir, "docs/03-instructions.md"))
    assert_fails_with("docs/03-instructions.md: is missing")
  end

  def test_a_chapter_file_not_in_the_grid_fails
    File.write(File.join(@dir, "docs/11-extra.md"), "# 11 · Extra\n")
    assert_fails_with("docs/11-extra.md: is a chapter file that grid.yml does not list")
  end

  def test_a_concept_section_missing_a_heading_fails
    File.write(File.join(@dir, "docs/03-instructions.md"), <<~MARKDOWN)
      # 03 · Instructions

      ## Instructions the agent reads first
      <!-- concept: instructions-first -->

      ### The mistake it prevents
      ### Keep as is
      ### Add your own
      ### In Boswell
    MARKDOWN
    assert_fails_with("the section for instructions-first needs the headings")
  end

  def test_a_term_without_a_definition_fails
    edit("docs/terms.md") { _1.sub(/^- \*\*Proof\*\*:.*$/, "- **Proof**:") }
    assert_fails_with('the term "Proof" has no definition')
  end

  def test_a_word_we_do_not_use_fails_in_prose
    edit("docs/01-principles.md") { "#{_1}\nThe agent writes its done list first.\n" }
    assert_fails_with('uses "done list"')
  end

  def test_a_word_we_do_not_use_passes_inside_code
    edit("docs/01-principles.md") { "#{_1}\nBoswell's hook is `pre-edit-done-criteria.rb`, which reads the `done list`.\n" }
    output, success = run_check
    assert success, output
  end

  def test_a_broken_link_fails
    edit("README.md") { "#{_1}\nSee [nothing](docs/nothing.md).\n" }
    assert_fails_with("links to docs/nothing.md, which does not exist")
  end

  def test_a_case_without_an_expected_result_fails
    folder = File.join(@dir, "examples/agent-hooks/refuse-unsafe-commands")
    FileUtils.mkdir_p(folder)
    File.write(File.join(folder, "cases.yml"), <<~YAML)
      rule: Refuse a git command that skips the git hooks.
      cases:
        - name: commit with --no-verify
          input: git commit --no-verify -m "wip"
    YAML
    assert_fails_with("commit with --no-verify needs expected")
  end

  # --- deliverables.yml: each test writes a short list of its own ---

  def write_deliverables(entries, version: "9.0.0")
    File.write(File.join(@dir, "deliverables.yml"), "version: #{version}\ndeliverables:\n#{entries}")
  end

  def test_a_deliverable_whose_file_is_missing_fails
    write_deliverables("  - promise: A template for a skill\n    paths: [README.md, examples/nothing.md]\n")
    assert_fails_with('"A template for a skill": lists examples/nothing.md, which does not exist')
  end

  def test_deleting_a_file_the_real_list_promises_fails
    File.delete(File.join(@dir, "examples/git-hooks/numbers-only-improve/check-limits"))
    assert_fails_with("lists examples/git-hooks/numbers-only-improve/check-limits, which does not exist")
  end

  def test_a_deliverable_with_neither_paths_nor_an_issue_fails
    write_deliverables("  - promise: A template for a skill\n")
    assert_fails_with('"A template for a skill": needs paths, or the number of the issue that will deliver it')
  end

  def test_a_deliverable_that_waits_for_an_issue_passes_before_its_version
    write_deliverables("  - promise: A template for a skill\n    issue: 12\n")
    output, success = run_check
    assert success, output
  end

  def test_a_deliverable_that_waits_for_an_issue_fails_once_VERSION_reaches_its_version
    write_deliverables("  - promise: A template\n    paths: [README.md]\n    issue: 12\n", version: "0.10.0")
    edit("VERSION") { "0.9.0\n" }
    output, success = run_check
    assert success, output

    edit("VERSION") { "0.10.0\n" }
    assert_fails_with("still waits for issue 12, but VERSION has reached 0.10.0")
  end

  def test_a_deliverable_whose_issue_was_read_as_a_comment_fails
    write_deliverables("  - promise: A template for a skill\n    issue: #12\n")
    assert_fails_with("needs its issue as a number without #")
  end

  def test_a_misspelled_key_in_a_deliverable_fails
    write_deliverables("  - promise: A template for a skill\n    paths: [README.md]\n    isue: 12\n")
    assert_fails_with("has an unknown key: isue")
  end

  def test_a_deliverable_whose_test_ci_does_not_run_fails
    File.write(File.join(@dir, "test/new_test.rb"), "")
    write_deliverables("  - promise: A new example\n    paths: [test/new_test.rb]\n")
    assert_fails_with("lists test/new_test.rb, which .github/workflows/check.yml does not run")
  end

  def test_a_missing_or_empty_list_of_deliverables_fails
    write_deliverables("")
    assert_fails_with("deliverables.yml: needs a non-empty `deliverables:` list")

    File.delete(File.join(@dir, "deliverables.yml"))
    assert_fails_with("deliverables.yml: is missing")
  end
end

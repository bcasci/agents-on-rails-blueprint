# frozen_string_literal: true

# Tests for the starter exceptions check, examples/git-hooks/checks-at-commit-and-push/check-exceptions. Each
# test runs the script, saved as bin/check-exceptions, in a throwaway repo that has the example linter rules.
# Some also run RuboCop, StandardRB and Herb there, to prove that the comment it judges is one they obey.
#
# It needs git, the rubocop and standard gems, and Node with network access (npx fetches Herb).
#
# Run: ruby test/check_exceptions_test.rb

require "minitest/autorun"
require "date"
require "fileutils"
require "open3"
require "tmpdir"
require "yaml"

class CheckExceptionsTest < Minitest::Test
  EXAMPLES = File.expand_path("../examples/git-hooks/checks-at-commit-and-push", __dir__)
  STARTER = File.expand_path("../examples/ci-and-pull-request/one-command-runs-every-check/harness.yml", __dir__)
  RULE = "Custom/NoValidateFalse"
  MODEL = "app/models/customer.rb"
  TODAY = Time.now.utc.to_date # the script reads the date in UTC
  VIEW = "app/views/customers/show.html.erb"

  def setup
    @repo = Dir.mktmpdir("check-exceptions")
    FileUtils.cp_r("#{EXAMPLES}/custom-linter-rules/.", @repo)
    write "bin/check-exceptions", File.read("#{EXAMPLES}/check-exceptions")
    File.chmod(0o755, File.join(@repo, "bin/check-exceptions"))
    system("git", "init", "-q", @repo, exception: true)
    exceptions
  end

  def teardown = FileUtils.rm_rf(@repo)

  # --- The whole life of an exception ---

  def test_an_approved_exception_lets_one_file_break_one_rule_until_its_date
    write MODEL, "customer.save(validate: false)\n"
    linters_find [RULE]

    write MODEL, "customer.save(validate: false) # rubocop:disable #{RULE}\n"
    linters_find []
    assert_fails "#{MODEL}:1: this comment turns off #{RULE} with no approved exception"

    exceptions entry("until" => TODAY)
    assert_passes

    exceptions entry("until" => TODAY - 1)
    assert_equal ["config/harness.yml: the exception for #{RULE} in #{MODEL} ended on #{TODAY - 1}. Fix the code " \
                  "and remove the entry, or ask the owner to renew it. Its reason was: An old import."], assert_fails
  end

  def test_it_covers_an_erb_rule_too
    write VIEW, "<h1>Customers</h1> <%# herb:disable custom-no-literal-text %>\n"
    herb_finds_nothing
    assert_fails "#{VIEW}:1: this comment turns off custom-no-literal-text with no approved exception"

    exceptions entry("check" => "custom-no-literal-text", "subject" => VIEW)
    assert_passes
  end

  # --- The entry ---

  def test_an_entry_needs_every_key
    %w[check subject reason].each do |key|
      exceptions entry(key => " ")
      assert_fails "needs #{key}."
    end
    exceptions "not an entry"
    assert_fails "needs check and subject and reason."
  end

  def test_an_entry_needs_an_end_date
    [nil, "soon"].each do |value|
      exceptions entry("until" => value)
      assert_fails "the exception for #{RULE} in #{MODEL} needs an end date"
    end
  end

  def test_an_end_date_is_at_most_90_days_ahead
    exceptions entry("until" => TODAY + 90)
    assert_passes
    exceptions entry("until" => TODAY + 91)
    assert_fails "more than 90 days ahead. The latest end date today is #{TODAY + 90}."
  end

  def test_an_entry_covers_only_its_own_file_and_rule
    write MODEL, "customer.save(validate: false) # rubocop:disable #{RULE}\n"
    exceptions entry("subject" => "app/models/order.rb"), entry("check" => "Custom/NoSleepOrSkipInTest")
    assert_fails "#{MODEL}:1: this comment turns off #{RULE}"
  end

  # --- The comment ---

  def test_it_reads_each_form_of_the_comment_that_turns_a_rule_off
    ["# rubocop:disable Style/For, #{RULE}", "# rubocop:todo #{RULE} -- later", "# standard:disable #{RULE}",
     "# rubocop : disable-next #{RULE}", "# old import # rubocop:disable #{RULE}", "# rubocop:next -#{RULE}",
     "# rubocop:push +Style/For -#{RULE}", "# rubocop:disable NoValidateFalse"].each do |comment|
      write MODEL, "\n#{comment}\n"
      assert_equal 1, assert_fails("#{MODEL}:2: this comment turns off #{RULE}").size, comment
    end
  end

  def test_an_erb_comment_can_turn_a_rule_off_for_the_whole_file
    write VIEW, "<p></p>\n<%# herb:disable html-img-require-alt, custom-no-literal-text 2 %>\n"
    assert_fails "#{VIEW}:2: this comment turns off custom-no-literal-text"
  end

  def test_no_exception_covers_a_comment_that_turns_off_every_rule
    { MODEL => ["# rubocop:disable all", "# rubocop:disable Custom"],
      VIEW => ["<%# herb:disable all %>", "<%# herb:linter ignore %>"] }.each do |path, comments|
      comments.each do |comment|
        write path, "#{comment}\n"
        exceptions entry("check" => "all", "subject" => path), entry("check" => "Custom", "subject" => path)
        assert_fails "#{path}:1: this comment turns off every custom linter rule"
      end
      write path, ""
    end
  end

  def test_it_accepts_what_turns_no_custom_rule_off
    write MODEL, <<~RUBY
      x = 1 # rubocop:disable Style/For
      # rubocop:enable #{RULE}
      # rubocop:push +#{RULE}
      TEXT = "# rubocop:disable #{RULE}"
    RUBY
    write VIEW, "<%# herb:disable html-img-require-alt %>\n"
    write "docs/notes.md", "Never write # rubocop:disable #{RULE}\n"
    assert_passes
  end

  def test_it_reads_a_ruby_script_with_no_extension
    write "bin/import", "#!/usr/bin/env ruby\n# rubocop:disable #{RULE}\n"
    assert_fails "bin/import:2: this comment turns off #{RULE}"
  end

  def test_it_leaves_out_the_code_of_gems
    write "vendor/bundle/ruby/3.3.0/gems/some_gem/lib/some_gem.rb", "# rubocop:disable all\n"
    assert_passes
  end

  # --- The starter config/harness.yml ---

  def test_the_starter_harness_file_passes
    FileUtils.cp(STARTER, File.join(@repo, "config/harness.yml"))
    assert_passes
  end

  private

  def entry(changes = {})
    { "check" => RULE, "subject" => MODEL, "reason" => "An old import.", "until" => TODAY + 30 }.merge(changes)
  end

  def exceptions(*entries) = write("config/harness.yml", { "exceptions" => entries }.to_yaml)

  def write(path, text)
    full = File.join(@repo, path)
    FileUtils.mkdir_p(File.dirname(full))
    File.write(full, text)
  end

  def run_check
    output, status = Open3.capture2e("bin/check-exceptions", chdir: @repo)
    [output, status.exitstatus]
  end

  def assert_passes
    output, code = run_check
    assert_equal 0, code, output
  end

  # Returns the lines it printed.
  def assert_fails(message = "")
    output, code = run_check
    assert_equal 1, code, output
    assert_includes output, message
    output.lines(chomp: true)
  end

  def linters_find(rules)
    %w[rubocop standardrb].each do |linter|
      output, = Open3.capture2e(linter, "--cache", "false", MODEL, chdir: @repo)
      assert_equal rules, output.scan(%r{: (Custom/\w+):}).flatten.uniq, output
    end
  end

  def herb_finds_nothing
    version = YAML.load_file(File.join(@repo, ".herb.yml")).fetch("version")
    output, status = Open3.capture2e("npx", "--yes", "@herb-tools/linter@#{version}", "--no-color", chdir: @repo)
    assert status.success?, output
  end
end

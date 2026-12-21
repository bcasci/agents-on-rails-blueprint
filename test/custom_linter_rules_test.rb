# frozen_string_literal: true

# Tests for the example linter rules in
# examples/git-hooks/checks-at-commit-and-push/custom-linter-rules/. It runs the tests that ship with the
# examples, then runs RuboCop, StandardRB and Herb themselves in a copy of the folder, to prove that each
# one loads the rules from the settings files there.
#
# It needs the rubocop and standard gems, and Node with network access (npx fetches Herb).
#
# Run: ruby test/custom_linter_rules_test.rb

require "minitest/autorun"
require "fileutils"
require "open3"
require "tmpdir"
require "yaml"

EXAMPLE = File.expand_path("../examples/git-hooks/checks-at-commit-and-push/custom-linter-rules", __dir__)
Dir[File.join(EXAMPLE, "test/**/*_test.rb")].sort.each { |file| require file }

class CustomLinterRulesLoadTest < Minitest::Test
  # One file that breaks each rule.
  BAD_CODE = {
    "app/models/customer.rb" => "customer.save(validate: false)\n",
    "db/migrate/20270101000000_fill_status.rb" => "Customer.update_all(status: 1)\n",
    "test/models/customer_test.rb" => "sleep 1\n",
    "app/views/customers/show.html.erb" => "<h1>Customers</h1>\n<p><%= if paid then 1 else 2 end %></p>\n"
  }.freeze
  RUBY_RULES = %w[Custom/NoDataChangeInMigration Custom/NoSleepOrSkipInTest Custom/NoValidateFalse].freeze
  ERB_RULES = %w[custom-no-conditional-in-output-tag custom-no-literal-text].freeze

  def setup
    @dir = Dir.mktmpdir("custom-linter-rules")
    FileUtils.cp_r("#{EXAMPLE}/.", @dir)
    BAD_CODE.each do |path, code|
      FileUtils.mkdir_p(File.dirname(File.join(@dir, path)))
      File.write(File.join(@dir, path), code)
    end
  end

  def teardown = FileUtils.rm_rf(@dir)

  def test_rubocop_loads_the_ruby_rules
    assert_refuses RUBY_RULES, "rubocop", "--cache", "false", *ruby_files
  end

  def test_standardrb_loads_the_ruby_rules
    assert_refuses RUBY_RULES, "standardrb", "--cache", "false", *ruby_files
  end

  def test_herb_loads_the_erb_rules
    version = YAML.load_file(File.join(@dir, ".herb.yml")).fetch("version")
    assert_refuses ERB_RULES, "npx", "--yes", "@herb-tools/linter@#{version}", "--no-color"
  end

  private

  def ruby_files = BAD_CODE.keys.grep(/\.rb\z/)

  def assert_refuses(rules, *command)
    output, status = Open3.capture2e(*command, chdir: @dir)
    output.force_encoding("UTF-8")
    assert_equal 1, status.exitstatus, output
    assert_equal rules, output.scan(%r{Custom/\w+|(?<=\()custom-[\w-]+(?=\))}).uniq.sort, output
  end
end

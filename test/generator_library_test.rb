# frozen_string_literal: true

# Tests for the example generators in examples/agent-session/generator-library/. It makes a small Rails
# app, copies the folder into it, runs the tests that ship with the generators there, and then uses the
# generators on the command line as an agent would.
#
# It needs the rails, sqlite3 and minitest gems:
#   gem install rails:8.1.4.1 sqlite3 --no-document
#
# Run: ruby test/generator_library_test.rb

require "bundler"
require "minitest/autorun"
require "fileutils"
require "open3"
require "tmpdir"

class GeneratorLibraryTest < Minitest::Test
  LIBRARY = File.expand_path("../examples/agent-session/generator-library", __dir__)

  def self.app
    @app ||= Dir.mktmpdir("generator-library").tap do |dir|
      Minitest.after_run { FileUtils.rm_rf(dir) }
      output, status = Open3.capture2e("rails", "new", dir, "--minimal", "--skip-bundle", "--skip-git", "--name=shop", "--skip-asset-pipeline", "--quiet")
      raise output unless status.success?

      File.write(File.join(dir, "Gemfile"), <<~RUBY)
        source "https://rubygems.org"
        gem "rails", "~> 8.1.0"
        gem "sqlite3"
      RUBY
      FileUtils.cp_r("#{LIBRARY}/.", dir)
      settings = File.join(dir, "config/application.rb")
      File.write(settings, File.read(settings).sub("ignore: %w[assets", "ignore: %w[generators assets"))
    end
  end

  def run_in_app(*command)
    Bundler.with_unbundled_env { Open3.capture2e(*command, chdir: self.class.app) }
  end

  def setup
    output, status = run_in_app("bundle", "install", "--local", "--quiet")
    assert status.success?, output
  end

  def test_the_tests_that_ship_with_the_generators_pass
    output, status = run_in_app("bin/rails", "test", "test/lib/generators")

    assert status.success?, output
    assert_match(/[1-9]\d* runs, .* 0 failures, 0 errors, 0 skips/, output)
  end

  # The tests make an Invoice, and a reader's app may well have one.
  def test_the_tests_pass_when_the_app_has_a_model_with_the_same_name
    model = File.join(self.class.app, "app/models/invoice.rb")
    File.write(model, "class Invoice\nend\n")
    output, status = run_in_app("bin/rails", "test", "test/lib/generators")

    assert status.success?, output
    assert_match(/[1-9]\d* runs, .* 0 failures, 0 errors, 0 skips/, output)
  ensure
    FileUtils.rm_f(model)
  end

  def test_the_generated_model_migrates_loads_and_saves
    [%w[Customer name:string], %w[Order customer:references total_cents:integer]].each do |arguments|
      output, status = run_in_app("bin/rails", "generate", "custom:model", *arguments)
      assert status.success?, output
    end
    output, status = run_in_app("bin/rails", "db:migrate")
    assert status.success?, output

    output, = run_in_app("bin/rails", "runner", 'puts Order.create!(customer: Customer.create!(name: "Ann")).persisted?')
    assert_equal "true", output.lines.last.to_s.strip, output
  end
end

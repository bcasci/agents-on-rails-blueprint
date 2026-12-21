# config/ci.rb: a starter. Rails' bin/ci runs this file. Instead of its own list of steps, it reads
# the `ci` steps of config/checks.yml, the list the git hooks also use, and gives each one to Rails as
# a step. bin/checks runs the step, so its output goes to tmp/checks/ and the screen stays short.
# Every step runs and the run fails at the end, as in Rails; a failed fail_fast step stops it.
require "yaml"

CHECKS = YAML.load_file(File.expand_path("checks.yml", __dir__)).fetch("steps")
                   .select { |check| check.fetch("when").include?("ci") }

CI.run do
  CHECKS.each do |check|
    step check.fetch("name"), "bin/checks", "ci", check.fetch("name")
    break if check["fail_fast"] && !success?
  end
end

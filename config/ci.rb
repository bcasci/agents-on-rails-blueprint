# config/ci.rb: a starter. Rails' bin/ci runs this file. Instead of its own list of steps, it reads
# the `ci` steps of config/checks.yml, the list the git hooks also use, and gives each one to Rails as
# a step. bin/checks runs the step, so its output goes to tmp/checks/ and the screen stays short.
# Every step runs and the run fails at the end, as in Rails; a failed fail_fast step stops it.
#
#   bin/ci                  every group, in the order the list first names them
#   bin/ci --group NAME     only the steps of that group, so CI can run the groups side by side
#
# A step's group is its `group` key. A step without one is in the group "checks".
require "yaml"

CHECKS = YAML.load_file(File.expand_path("checks.yml", __dir__)).fetch("steps")
  .select { |check| check.fetch("when").include?("ci") }
  .group_by { |check| check.fetch("group", "checks") }

group = ARGV[1] if ARGV[0] == "--group"
# bin/ci is a command line script, so it stops with a message when it is called wrongly.
# standard:disable Rails/Exit
abort "bin/ci: run it alone, or with --group NAME. The groups: #{CHECKS.keys.join(", ")}." unless
  ARGV.empty? || CHECKS.key?(group)
# standard:enable Rails/Exit
STEPS = group ? CHECKS[group] : CHECKS.values.flatten

CI.run do
  STEPS.each do |check|
    step check.fetch("name"), "bin/checks", "ci", check.fetch("name")
    # Stop when this fail_fast step failed. success? would also be false after an earlier failed step.
    break if check["fail_fast"] && !results.last
  end
end

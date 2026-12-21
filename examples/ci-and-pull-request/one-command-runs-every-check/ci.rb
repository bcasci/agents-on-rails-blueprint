# config/ci.rb: a starter. Rails 8.1 and later generate bin/ci, which runs this file.
# The agent runs `bin/ci` before it pushes. CI runs the same command (see ci.yml in this folder).
# Add one step per check. A step fails the run when its command exits with a non-zero code.

CI.run do
  step "Setup", "bin/setup --skip-server"

  # Linters and custom checks. Each new check your repo adds is one more line here.
  step "Style: Ruby", "bin/rubocop"
  # step "Style: ERB", "bundle exec herb lint"            # add your own
  # step "Style: translations", "bin/i18n-tasks missing"  # add your own

  # Security scans.
  step "Security: Brakeman", "bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error"
  step "Security: Importmap audit", "bin/importmap audit"

  # Tests.
  step "Tests: Rails", "bin/rails test"
  step "Tests: System", "bin/rails test:system"

  # Advice only: prints findings and never fails. Say so beside each such step.
  # step "Advice: reek", "bin/reek --failure-exit-code 0 app"
end

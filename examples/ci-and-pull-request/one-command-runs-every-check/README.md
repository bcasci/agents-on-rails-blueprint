# One command runs every check

Examples for the section [One command runs every check](../../../docs/07-ci-and-pull-request.md#one-command-runs-every-check) of chapter 07.

| File | What it is |
| --- | --- |
| [harness.yml](harness.yml) | A starter `config/harness.yml`: the harness's settings in one file, which only the owner merges. Its `checks` section is the one list of checks. Each step has a name, a command, the moments it runs at (commit, push, ci), the kinds of files it checks, an optional structured report, an optional `group` for CI, and an optional `fail_fast`. The comment above the section explains each key. The other sections hold the limits, the approved exceptions, the rule files and the kinds of files that come from a generator; each section's comment links its chapter. |
| [checks](checks) | A starter `bin/checks`, in plain Ruby with no gems: `bin/checks commit` and `bin/checks push` run the steps for that moment, for the git hooks, and `bin/checks ci NAME` runs one `ci` step, for `bin/ci`; writes each step's output to `tmp/checks/`, and exits 0, 1 or 2. `test/checks_runner_test.rb`, at the root of this repo, proves it. |
| [ci](ci) | `bin/ci` as Rails 8.1 generates it, unchanged. It runs `config/ci.rb`. |
| [ci.rb](ci.rb) | A starter `config/ci.rb`. It reads the `ci` steps of the `checks` section of `config/harness.yml` and gives each to Rails as a step that runs `bin/checks ci NAME`, so `bin/ci` and the git hooks share one list. `bin/ci --group NAME` runs only the steps whose `group` is NAME, so CI can run groups as separate jobs. |
| [ci.yml](ci.yml) | A starter GitHub Actions workflow. It runs `bin/ci` on every push to a pull request and to `main`, and posts one status named `ci` on the commit it checked. |
| [boswell-ci-result.yml](boswell-ci-result.yml) | An excerpt from Boswell's workflow: the last job, which waits for every group of checks and then posts the single status. |

# Checks at commit and push: examples

The examples for [Checks at commit and push](../../../docs/06-git-hooks.md#checks-at-commit-and-push).

| File | What it is |
| --- | --- |
| [pre-commit](pre-commit) | A starter commit hook: one line that runs `bin/checks commit`, the `commit` steps of `config/harness.yml` on the staged files. The list and the runner are in [one-command-runs-every-check](../../ci-and-pull-request/one-command-runs-every-check/). |
| [pre-push](pre-push) | A starter push hook: one line that runs `bin/checks push`, the `push` steps on every commit being pushed, because a rebase or a merge commits without running the commit hook. |
| [setup.sh](setup.sh) | The one git setting that turns the hooks on, and the three places to run it: `bin/setup`, the agent's session start, and any cloud environment. |
| [custom-linter-rules/](custom-linter-rules/) | Five working custom linter rules, three for Ruby and two for ERB templates. Each has its code, its test and the standards document it points to. The folder also has the settings that load them in RuboCop, StandardRB and Herb. |
| [check-exceptions](check-exceptions) | A starter `bin/check-exceptions`, a `ci` step. It fails when a comment turns off a custom linter rule and the `exceptions` section of `config/harness.yml` has no entry for that file and rule, and when an entry has no reason, has no end date, is past its end date, or ends more than 90 days ahead. |
| [boswell-cop-disable-check.rb](boswell-cop-disable-check.rb) | The part of Boswell's own check that decides which comments turn off one of its rules without the owner's approval. |
| [boswell-pre-commit.sh](boswell-pre-commit.sh) | Boswell's commit hook, cut to the RuboCop and Herb part. |
| [boswell-pre-push.sh](boswell-pre-push.sh) | Boswell's push hook, whole. |
| [boswell-no-validate-false.rb](boswell-no-validate-false.rb) | One of Boswell's own linter rules. Its message names the fix, not only the problem. |

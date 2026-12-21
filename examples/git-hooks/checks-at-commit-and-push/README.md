# Checks at commit and push: examples

The examples for [Checks at commit and push](../../../docs/06-git-hooks.md#checks-at-commit-and-push).

| File | What it is |
| --- | --- |
| [pre-commit](pre-commit) | A starter commit hook, written as a skeleton: one block per linter. Each block runs only when a file of its kind is staged, and a failure in one block does not stop the next. The RuboCop block is filled in; the ERB block shows where your template linter goes. [test/git_hooks_starter_test.rb](../../../test/git_hooks_starter_test.rb) proves, among other cases, that a commit of only an ERB file runs the ERB block. |
| [pre-push](pre-push) | A starter push hook. It runs the commit hook's checks again over everything the push sends, because a rebase or a merge commits without running the commit hook. It checks every pushed branch, even after one fails. |
| [setup.sh](setup.sh) | The one git setting that turns the hooks on, and the three places to run it: `bin/setup`, the agent's session start, and any cloud environment. |
| [custom-cops.rubocop.yml](custom-cops.rubocop.yml) | How to load your own linter rules, so the commit hook runs them with no change to the hook. |
| [boswell-pre-commit.sh](boswell-pre-commit.sh) | Boswell's commit hook, cut to the RuboCop and Herb part. |
| [boswell-pre-push.sh](boswell-pre-push.sh) | Boswell's push hook, whole. The starter above is based on it. |
| [boswell-no-validate-false.rb](boswell-no-validate-false.rb) | One of Boswell's own linter rules. Its message names the fix, not only the problem. |

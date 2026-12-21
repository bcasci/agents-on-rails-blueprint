# 06 · Git hooks

This chapter covers the git hooks column of the grid: the checks that git runs on the agent's own machine when the agent commits and when it pushes. They act at two moments: at commit (git's `pre-commit` hook) and at push (git's `pre-push` hook). They are the last checks before the work leaves the machine, and they do not depend on which coding tool the agent uses.

The chapter has two concepts. The first is the hooks themselves and what they run. The second is how a repo can add a strict check today, even when the code already breaks it in many places, and make sure the code only gets better from there.

## Checks at commit and push
<!-- concept: checks-at-commit-and-push -->

**When it acts:** At commit · git's `pre-commit` hook. At push · git's `pre-push` hook.

When the agent commits, a git hook runs the linters on the files being committed. When the agent pushes, a second hook runs the same linters over everything the push sends. If a linter finds a problem, git refuses the commit or the push and the hook's message says what to fix. The agent fixes it and tries again, all within seconds and before anything reaches CI.

### The mistake it prevents

Without these hooks, a style or pattern problem is found only in CI. By then the agent has committed and pushed, and it waits minutes for a result. It fixes the problem and pushes again, and each extra round costs time and tokens. A linter at commit finds the same problem in seconds, while the agent still has the change in mind.

A commit hook alone has a gap. Some git commands create commits without running it, such as a rebase, which replays commits onto a newer main branch, or a merge that has no conflicts. Boswell added its push hook for this reason: a problem could reach CI even though every commit the agent typed had passed the commit hook. The push hook closes the gap by checking everything the push sends.

### Keep as is

- **A commit hook checks what is being committed.** It runs on the staged files only, meaning the changes the agent has marked with `git add` for this commit. That keeps it fast enough to run on every commit. It reads a copy of the staged content, not the files on disk, so an edit that is not part of the commit cannot make it pass or fail.
- **A push hook checks everything being pushed.** For each branch pushed, it runs the same checks over all files changed since the branch left the default branch, usually main. `bin/checks` reads the default branch from git (`origin/HEAD`, which git records when it clones a repo); in a repo whose remote was added by hand, `git remote set-head origin --auto` records it.
- **The checks are steps in one list, and every step runs.** The hooks hold no checks of their own. Each one is a single line that calls `bin/checks` with the moment, `commit` or `push`. `bin/checks` reads the same list of steps that `bin/ci` runs in CI (chapter [07](07-ci-and-pull-request.md#one-command-runs-every-check)), and each step says which kinds of files it checks, such as Ruby files for RuboCop or ERB templates for the ERB linter. A step with no matching file changed is skipped, and says so. Every other step runs, even after one fails, so one commit reports every problem; the run fails at the end. A step marked to stop the run on failure is the only exception.
- **The hooks are part of the repo.** They live in a folder in the repo, such as `.githooks/`, so they are reviewed and versioned like any other code.
- **The hooks are turned on everywhere the agent works.** git does not install hooks when a repo is cloned. Each copy must run `git config core.hooksPath .githooks` once. The setup script runs it for people, and an agent hook runs it each time a session starts (Claude Code: SessionStart), so every agent session has the hooks, even in a fresh copy. This is the "Session starts" box of the agent hooks column.
- **The agent cannot skip them.** git lets anyone skip its hooks with `--no-verify`. An agent hook refuses that command, and any command that changes where git looks for hooks. Chapter [05 · Agent hooks](05-agent-hooks.md) describes it.
- **Each refusal says what to do.** The screen shows each step's result and the file that holds its output, then one line that names the next step, for example: "bin/checks commit: 1 of 2 failed (rubocop). Read the files above, then fix them, stage the fixes, and commit again."

### Set for your repo

- **Which linters run.** Mark a step with `commit` and `push` in its `when` list to run it in the hooks. Choose the linters that finish in a few seconds on a handful of files. Each one should be a linter the repo already runs in CI, so the agent sees the same result in both places. Slow checks, such as the full test suite, belong in CI (chapter [07 · CI and the pull request](07-ci-and-pull-request.md)), not in a hook that runs on every commit.

### Add your own

Each of these is one more step in the list, with the kinds of files it checks and `commit` and `push` in its `when` list. Neither hook changes.

- **RuboCop**, the usual Ruby linter, on staged Ruby files.
- **Herb**, a linter for the HTML in ERB templates, on staged `.erb` files.
- **i18n-tasks**, which finds missing and unused translations, when a translation file or a translation call changes.
- **Prettier**, a formatter, on staged Markdown, JavaScript or CSS.
- **Your custom linter rules.** A custom linter rule is a linter rule a team writes for its own conventions. Once loaded in the linter's configuration, it runs in the linter's step with no change to the list or the hooks. This is where most of a repo's own rules end up: when the agent keeps forgetting a written rule, and a pattern in the code can show the mistake, write the rule as a linter rule (principle 1 in [01 · Principles](01-principles.md)). Give it a message that names the fix, not only the problem.

Boswell has more than sixty custom RuboCop rules. One example: Rails lets code save a record with `validate: false`, which skips every validation. Boswell's rule refuses it and says what to do instead:

```text
Do not pass `validate: false`: it skips every rule. Give the skipped rule a named context
(`validate ..., except_on: :import`) and save with it (docs/standards/models.md "Skipped rule").
```

The rule's message points to the standards document that explains it, so the agent can read the reason as well as the fix.

A linter for ERB templates can have custom rules too. Boswell has four for Herb. One refuses text typed straight into a view, because text that a visitor reads comes from the translation files.

The folder [custom-linter-rules/](../examples/git-hooks/checks-at-commit-and-push/custom-linter-rules/) has five working rules to copy or learn from, based on Boswell's and made general. Each has its code, a test and the document its message points to:

- Three check Ruby, through RuboCop or StandardRB: no `save(validate: false)`, no data change in a migration, and no `sleep` or `skip` in a test.
- Two check ERB templates, through Herb: no text typed into a view, and no `if`, `unless` or `case` inside `<%= %>`.

The folder's README shows the line that loads them, what to keep, what to set for your repo, and how to add a rule of your own.

A written rule can become a check. First look for a ready-made one: RuboCop's Rails rules already include `Rails/DefaultScope`, which refuses `default_scope`, so that rule does not need a line in your standards documents too. The example repo uses it, through [a small class](https://github.com/bcasci/agents-on-rails-example/blob/main/lib/rubocop/cop/custom/no_default_scope.rb), because StandardRB does not let a settings file switch on a rule that it leaves off. When no ready-made rule fits, the written rule is a candidate for one of your own. For example, "a callback changes only its own record", in [docs/standards/models.md](../examples/agent-session/generator-library/docs/standards/models.md#callbacks), is only a written rule today. No linter rule here checks it.

- **Approved exceptions to your custom rules.** A comment such as `# rubocop:disable Custom/NoValidateFalse` turns a rule off, and an agent can write that comment as easily as it can fix the code. So a comment alone is not enough: the `exceptions` section of `config/harness.yml` must also name the file, the rule and the reason. Only the owner merges a change to that file, so only the owner approves. The starter [check-exceptions](../examples/git-hooks/checks-at-commit-and-push/check-exceptions) runs in CI. It fails when a custom rule is turned off with no entry. The [README of the example rules](../examples/git-hooks/checks-at-commit-and-push/custom-linter-rules/README.md#when-a-rule-must-be-broken) shows both parts for RuboCop. The check covers your custom rules only; a comment that turns off one of the linter's own rules goes through the normal review.

### In Boswell

Boswell's push hook is short. It hands each pushed branch to the commit hook, with the range to check:

```bash
# .githooks/pre-push (excerpt)
while read -r _ local _ _; do
  case "$local" in *[!0]*) ;; *) continue ;; esac
  if ! base="$(git merge-base origin/main "$local")"; then
    echo "[pre-push] $local has no merge base with origin/main; its lints are skipped."
    continue
  fi
  GIT_INDEX_FILE="$INDEX" git read-tree "$local"
  GIT_INDEX_FILE="$INDEX" LINT_BASE="$base" "$(dirname "$0")/pre-commit" </dev/null
done
```

Notice that the push hook has no linters of its own. The commit hook is the one list of what runs, so a linter added there is checked at both moments. Boswell's commit hook runs RuboCop, Herb, a check that each translation has its Spanish twin, i18n-tasks and Prettier, and lints the written requirements (specs) that the agent writes in Markdown. A step in CI, not in the hook, fails a change that turns off one of Boswell's own RuboCop rules, unless the owner listed that rule for that file in an approvals file. Unlike the blueprint's starter, the commit hook stops at the first linter that fails. It copies the staged files to a temporary folder first, so the linters never see an unstaged edit.

The folder [examples/git-hooks/checks-at-commit-and-push/](../examples/git-hooks/checks-at-commit-and-push/) has the two one-line hooks to copy (the list of steps and the command that runs them are with chapter [07](07-ci-and-pull-request.md#one-command-runs-every-check)), the setup line in the three places it belongs, five custom linter rules with their tests, the check of approved exceptions, and the Boswell files these come from.

## Numbers that only improve
<!-- concept: numbers-only-improve -->

**When it acts:** At commit · git's `pre-commit` hook, for the linters. On every push to a pull request · CI, for numbers that need the whole repo to measure.

A strict new check usually fails on day one, because the code already breaks it in many places. This concept lets a repo turn the check on anyway. The problems that already exist are written to a list, and the check ignores them, so only new problems fail. Numbers the repo measures, such as lines of test per line of code, get a limit that can be tightened but never loosened. Together they make sure the code can only get better.

### The mistake it prevents

Without a list of existing problems, a team must choose between two bad options: fix every old problem before turning on a new check, which can take weeks, or never turn it on. With the list, the check protects all new code from the first day.

Without limits, slow drift goes unnoticed. Each change adds a few more lines of test than it needs, or makes a file a little longer, and no single change looks wrong. Boswell limits lines of test per line of code for this reason, so the test suite grows only as fast as the code it proves. When the limit is reached, the refusal tells the agent to prove each behavior once, in one test, and remove the repeats.

The second half of the rule matters as much as the first. An agent that cannot fix a problem may try to add it to the list, or raise the limit until the check passes. So the list may only shrink and a limit may only tighten. Moving either one the other way needs the owner.

### Keep as is

- **Existing problems are recorded in a list, so only new problems fail.** An entry names a file and a rule, not a line number, because lines move when code above them changes.
- **The list only shrinks.** A change may remove the entry of a fixed problem. A change that adds an entry fails, unless the owner approved it.
- **A limit can be lowered but never raised.** When a change improves the number, it lowers the limit to the new value, plus the same small margin, in the same change. A change that loosens the limit fails, unless the owner approved it. For a number where higher is better, such as test coverage, the directions are reversed.
- **Only the owner can loosen them.** Removing an entry or lowering a limit needs no approval from the check. Adding an entry or raising a limit needs the owner, either because the file is a rule file that only the owner merges (see the merge rules in chapter [07 · CI and the pull request](07-ci-and-pull-request.md)), or because a check refuses the change unless the owner approved it in a rule file. The limits live in the `limits` section of `config/harness.yml`, a rule file, so every change to a limit, a tightening included, merges only by the owner. The list of recorded existing problems stays in the linter's own file, such as `.rubocop_todo.yml`, which is not a rule file, so a change that only removes entries merges normally.
- **The refusal says to improve the number, not to change the limit.**

The exact behavior is written as a rule with example inputs in [examples/git-hooks/numbers-only-improve/](../examples/git-hooks/numbers-only-improve/): [RULE.md](../examples/git-hooks/numbers-only-improve/RULE.md) states it, and [cases.yml](../examples/git-hooks/numbers-only-improve/cases.yml) gives seventeen example inputs with the expected decision and message. An agent that builds the check in another repo can test it against those examples.

The same folder has a starter for the limits, which passes the nine examples about them: [check-limits](../examples/git-hooks/numbers-only-improve/check-limits), saved as `bin/check-limits` and run as a `ci` step. It compares the change with the main branch, so it sees when a limit was loosened or removed. When the number got better, it says which tighter limit the agent may propose. When a change loosens a limit, it prints a note and passes, because the limits are in a rule file: only the owner merges that change, and the merge is the approval. If agents can merge a change to that file in your repo, change the marked place in the script so that the check fails instead.

### Set for your repo

- **Which numbers.** Pick numbers that a script can measure the same way every time, and that tend to drift: the problems each linter finds, lines of test per line of code, the length of files that agents keep growing.
- **Their starting values.** Record the list from today's code, with the linter's own tool where it has one (RuboCop writes `.rubocop_todo.yml` with `rubocop --auto-gen-config`). Set each limit in the `limits` section of `config/harness.yml`, at today's measured number, or a little above it so that a small fix does not fail. For example, Boswell limits the length of a few files that agents kept growing, and sets each limit 10 percent above the file's length, at least 5 lines.

Linter lists belong in the commit hook, because the linter already runs there. A number that needs the whole repo, such as lines of test per line of code from `bin/rails stats`, is too slow for every commit, so it runs in CI.

### Add your own

- **Test coverage**, as a floor that can rise but never fall. The starter has it in comments, at the place for your own measurements.
- **Known slow queries**, as a list of the queries that are slow today, so a new slow query fails.
- Any other number a script can measure, such as the count of warnings from a security scanner or the time the test suite takes.

### In Boswell

Boswell records existing RuboCop problems with RuboCop's own todo file, which the main configuration loads first:

```yaml
# .rubocop.yml (excerpt)
# .rubocop_todo.yml records the offenses that existed when a cop was turned on, so only new offenses
# fail. A cleanup chore removes its entries.
inherit_from:
  - .rubocop_todo.yml
  - config/rubocop/boswell-models.yml
```

The limit on test lines per code line is one number in one file. A CI step measures it and fails when the number is above the limit:

```yaml
# config/test_ratio.yml
# Lower it to the new ratio whenever a change brings the ratio down; never raise it.
ceiling: 1.65
```

Notice the two ways Boswell stops a list or a limit from moving the wrong way. A separate CI step fails a change that adds an entry for one of Boswell's own linter rules, unless the owner listed it in an approvals file. And the file of length limits, `.claude/build/ceilings.yml`, is a rule file, so only the owner can merge a raise. The weekly cleanup (chapter [08 · The weekly cleanup](08-weekly.md)) then fixes the code behind the entries of the todo list, one linter rule at a time, in small changes. (In RuboCop's words, a cop is one linter rule and an offense is one place where the code breaks it.)

More excerpts are in [examples/git-hooks/numbers-only-improve/](../examples/git-hooks/numbers-only-improve/).

## What follows

The next chapter, [07 · CI and the pull request](07-ci-and-pull-request.md), covers the checks that run on a server for every push, and the rules for merging.

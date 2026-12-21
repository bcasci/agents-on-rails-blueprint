# 07 · CI and the pull request

This chapter covers the last column of the grid: what runs on a server after the agent pushes, and the rules for merging. The checks and the review act on every push to a pull request, through a CI workflow rather than an event of the coding tool. The merge rules act when the agent or a person asks to merge. A workflow is a file in the repo that tells the CI service which jobs to run and when.

Three ideas work together. One command runs every check, and CI posts its result as the first status. A second agent reviews the change, and CI posts its result as the second status. A pull request merges only when both statuses pass on its latest commit.

Nothing in this column depends on the coding tool. It works the same whichever agent wrote the change, and it works for changes a person wrote.

## One command runs every check
<!-- concept: one-command-runs-every-check -->

**When it acts:** On every push to a pull request · a CI workflow on `pull_request`. The agent can run the same command on its own machine, for example to repeat a failure CI reported.

The repo has one list of every automated check, and one command that runs it: the linters, the security scans, the custom checks and the tests. In this blueprint that command is Rails' `bin/ci`, and the blueprint calls it the CI run. CI runs it on every push and posts the result on the pull request as a status, a pass or fail mark tied to one commit. The git hooks read the same list, but run only the fast steps marked for commit and push (chapter [06](06-git-hooks.md#checks-at-commit-and-push)). While it works, the agent runs those hooks, the tests of what it changed and the review (chapter [04](04-the-agents-work.md#the-agent-tests-its-own-work)); the full CI run is left to CI.

### The mistake it prevents

When the git hooks and CI keep different lists of checks, they drift apart. A linter passes in the commit hook with one setting and fails in CI with another, or CI runs a check that no local command matches. The agent has to read a CI log, guess which local command matches, fix the problem and push again. With one list, a step that passed in a hook gives the same result in CI, and a failure in CI can be repeated on the agent's machine with the same command, or with just the step that failed.

A second mistake is a status that does not say what it covers. If each CI job posts its own result, a slow job can still be running while the others show green, and a person or a script reads "all green" too early. One status for all of the checks, posted only after the last job ends, removes that doubt.

### Keep as is

- One list of checks, one command. Each check is a step with a name, a command, the moments it runs at (commit, push, CI) and, optionally, the kinds of files it checks. The list is the `checks` section of `config/harness.yml`, the one file of the blueprint's own settings ([terms](terms.md)), so the git hooks can read it as well as CI. The harness file is a rule file, so a new step merges only by the owner: the agent proposes it, and the owner merges it.
- The one command is Rails' own `bin/ci`. Rails 8.1 and later generate it, and it runs `config/ci.rb`. The starter `config/ci.rb` reads the `ci` steps of that list and gives each one to Rails as a step, so `bin/ci` stays as Rails made it and there is still only one list. Each step runs through `bin/checks`, a small script that also runs the commit and push steps for the git hooks.
- Every step runs, even after one fails, so one run reports every problem, and the run fails at the end. A step that is slow or that later steps depend on can be marked to stop the run when it fails.
- Each step's output goes to a file, one per step: the tool's own structured report in whatever format it supports (JSON, XML, SARIF and so on), or else everything it printed. The screen shows only pass or fail and the file's path, so the agent reads the exact findings without searching a long log.
- `bin/ci` exits 0 when every step passed and 1 when any step failed. `bin/checks`, which the git hooks call, also exits 2 when it was called wrongly or the list cannot be read.
- Each moment runs its own set of steps from the one list. A step's `when` key names the moments it runs at:

  | Moment | Command | Steps it runs | Files it checks |
  | --- | --- | --- | --- |
  | Commit (git hook) | `bin/checks commit` | the steps marked `commit`: fast linters | the staged files |
  | Push (git hook) | `bin/checks push` | the steps marked `push`: usually the same linters | the files changed since the branch left the default branch |
  | CI, the CI run | `bin/ci` | the steps marked `ci`: every check, the tests and scans included | the whole repo |

  The agent's own checks while it works, the tests of what it changed and the review, are not steps in this list; chapter [04](04-the-agents-work.md#the-agent-tests-its-own-work) covers them.
- For its checks, the CI workflow runs `bin/ci` and nothing else. Nobody keeps a second list of checks in the workflow file. To repeat a failure, the agent runs `bin/ci`, or `bin/checks ci NAME` for the one step that failed: it is the same command `bin/ci` gives each step.
- CI also runs on each push to the main branch, as the workflow Rails generates does. A merge creates a new commit there, and only a commit whose checks passed is deployed.
- CI posts one status for the whole command, with a fixed name, on the latest commit of the pull request, or on the commit pushed to main. It posts "pending" when it starts and the final result when every part has ended.
- A failure names the step that failed, so the agent knows what to fix without reading the whole log.

### Set for your repo

- **Whether the agent runs the CI run before it pushes.** Boswell does not: the hooks, the tests of changed code and the review run while the agent works, and the full run is left to CI. A small repo whose full run takes a minute or two can have the agent run `bin/ci` before each push.
- **Which checks it includes, and when each runs.** Start with what your repo already runs: the linter, the tests and a security scan. Add a step whenever you turn a repeated review comment into a check. Mark a step as advice only, with the tool's own option, when it should print findings without failing, and say so in a comment beside it.
- **Which tools write a structured report.** For each tool, look up the option that writes its findings as data, and give it in the step's `output`.

### Add your own

- **Brakeman.** A security scanner for Rails. It is one step in the command, like any other.
- **A check of approved exceptions.** It fails when code turns off one of your custom linter rules without the owner's approval. Chapter [06](06-git-hooks.md#add-your-own) describes it. It runs only in CI, because it reads the whole repo, not only the files of one commit.
- **reek.** A tool that points out design problems in Ruby code. Boswell runs it as advice only.
- **Any other tool.** Each tool is one more step in the `checks` section of `config/harness.yml`. Its own settings stay in its own file, such as `.rubocop.yml`. CI and the git hooks pick it up with no change to the workflow file or the hooks.

If the full run gets slow, split it into groups that CI runs side by side, as Boswell does. Give a step a `group`; a step without one is in the group `checks`. `bin/ci` still runs every group, and `bin/ci --group tests` runs one. In the workflow, run one job per group with `bin/ci --group <name>`, and add a final job that waits for all of them and posts the one status.

### In Boswell

```ruby
# config/ci.rb (excerpt, output options removed)
def lint_steps
  step "Style: Ruby", "bin/rubocop"
  step "Style: ERB", "npx", "--yes", "@herb-tools/linter@0.11.1"
  step "I18n: missing keys", "bin/i18n-tasks", "missing"
  # No choice a Boswell generator marked is left undecided (lib/generator_todo_check.rb).
  step "Style: generator TODO markers", "bin/generator-todo-check"
  # Each Pundit policy has a test file that names each of its actions (lib/policy_test_check.rb).
  step "Style: policy tests", "bin/policy-test-check"
  # Advice only: reek prints the design smells and never fails the run.
  step "Advice: reek", "bin/reek", "--no-progress", "--failure-exit-code", "0", "app"
end
```

Notice that the repo's own checks, such as the policy test check, sit beside the standard tools as ordinary steps. In CI, Boswell runs each group of steps as its own job, and a final job that waits for all of them posts the single status `boswell/all-ci-jobs`. The starter `harness.yml` with its list of checks, the script that runs it (`checks`), the `config/ci.rb` that hands its `ci` steps and groups to Rails' `bin/ci`, a starter workflow and the Boswell excerpt are in [examples/ci-and-pull-request/one-command-runs-every-check/](../examples/ci-and-pull-request/one-command-runs-every-check/).

## Review by a second agent
<!-- concept: review-by-second-agent -->

**When it acts:** On every push to a pull request · a CI workflow on `pull_request`, beside the checks.

After the push, a separate AI agent reviews the change. This reviewing agent did not write the change and has no stake in it. Its review runs in three steps, and the first failed step ends the review:

1. A script, with no AI model, confirms that the pull request description holds the acceptance checklist and that every line is ticked.
2. The reviewing agent judges each ticked line: does the change really deliver it, and does the proof beside it exist?
3. The reviewing agent reviews the code against REVIEW.md, the file that says which problems block a merge.

CI posts the result as the second status, and writes the findings in a comment on the pull request.

You can start with step 1 alone. It needs no AI model and no credential, so the starter workflow ships with it running and with the reviewing agent commented out. Until you turn the agent on, the status says that only the checklist was counted and that no agent reviewed the code.

The checklist gets into the description through a pull request template, a file whose text GitHub puts in each new pull request. A person who opens a pull request on GitHub's website gets it automatically. An agent that opens one with a command must copy it in, so the instruction file says so.

### The mistake it prevents

An agent that reviews its own work tends to agree with itself. It remembers what it meant to write, not what it wrote. A second agent reads only the diff, the requirements and the rules, so it sees what is actually there.

Without the script in step 1, an agent can open a pull request with an unticked line, or with no checklist at all, and the review would spend a model run on a change that is plainly not finished. The script costs nothing and cannot be talked out of its answer.

Without the judgment in step 2, a ticked line is only the writing agent's claim. A line can be ticked with the name of a test that does not check that line's result. The reviewing agent catches this because it opens the test and reads it.

### Keep as is

- A script counts the checklist first. No ticked line, or any unticked line, fails the review before any model runs.
- The reviewing agent is a separate run, started by CI, with a fresh context. It never wrote the change.
- It judges each line of the acceptance checklist against the requirements, then the code against REVIEW.md.
- The review reads its rules (REVIEW.md, the review script and its prompt) from the base branch, the branch the pull request will merge into, not from the pull request itself. A pull request cannot weaken its own review. The reviewing agent also runs with the pull request's own agent settings, hooks and instruction files left out, because those are files the pull request wrote.
- The status says what was checked. When only the checklist was counted, it says so, and never says that the code was reviewed.
- Ticking a line runs the review again, so the status always matches the description as it is now.
- The code decides the status. If the agent gives no clear verdict, runs out of time or errors, the status is a failure or an error, never a pass.
- The status has a fixed name and goes on the latest commit of the pull request. Each new push gets a new review.
- GitHub takes the workflow file itself from the pull request, not from the base branch. So the files `.github/workflows/review.yml` and `.github/workflows/ci.yml` are rule files, which only the owner merges ([merge rules](#merge-rules)).

### Set for your repo

- **What REVIEW.md says blocks a merge.** Write down the few kinds of problem that must stop a merge in your repo: a bug the change introduces, a broken requirement, a missing permission check, a data leak, a behavior change with no test. Everything else is a suggestion that never blocks. A short, exact list gives steadier reviews than a long one. A template is in the examples folder.
- **When the reviewing agent starts.** It needs a credential for your coding tool, stored as a secret of the repo. The starter workflow lists the steps.
- **What happens to pull requests from Dependabot**, the GitHub service that opens pull requests to update gems and actions. It writes its own descriptions, so they never have a checklist. The starter lets them pass without one while every commit is Dependabot's own, because the `ci` status tests the update, and the status text says so. GitHub also gives those runs none of the repo's Actions secrets, so a reviewing agent could not run there.

### Add your own

- **Extra reviewers, such as a security review.** Add another reviewing step in the same workflow, or a separate workflow with its own status. Each extra reviewer follows the same pattern: rules from the base branch, a verdict the code reads, and a status with a fixed name.

### In Boswell

```bash
# .claude/scripts/done-count (excerpt)
# It reads the block between `<!-- done:start -->` and `<!-- done:end -->` in a PR body
# and counts the lines that start with `- [ ]` or `- [x]`. Nothing else is read.
block=$(sed -nE '/^<!-- done:start -->[[:space:]]*$/,/^<!-- done:end -->[[:space:]]*$/p' <<<"$text")
[ -n "$block" ] || { echo "no done list"; exit 1; }
open=$(grep -cE '^[[:space:]]*- \[ \]' <<<"$block")
checked=$(grep -cE '^[[:space:]]*- \[[xX]\]' <<<"$block")
[ "$open" -eq 0 ] || { echo "$open unchecked"; exit 1; }
[ "$checked" -gt 0 ] || { echo "nothing checked"; exit 1; }
echo "done: $checked checked"
```

Boswell's review workflow runs this count, then a criteria check (the reviewing agent judges each line), then the code review. It checks out the pull request into one folder and the base branch's rules into another, and the review reads its rules only from the second folder. The status is `boswell/review`. The excerpts, a REVIEW.md template, a pull request template and a starter workflow are in [examples/ci-and-pull-request/review-by-second-agent/](../examples/ci-and-pull-request/review-by-second-agent/).

## Merge rules
<!-- concept: merge-rules -->

**When it acts:** When the agent or a person asks to merge · a merge script reads the two statuses that CI posted on the latest push.

A pull request merges only when both statuses pass on its latest commit. A pull request that changes a rule file merges only by the owner. A merge never deploys.

### The mistake it prevents

Without a rule tied to the latest commit, a pull request can merge on an old green result: the checks passed, then the agent pushed one more fix, and the merge went through before the new checks ran.

Without the owner rule, an agent that keeps failing a check can change the check instead of the code. It edits REVIEW.md, raises a limit, or adds an exception to a linter rule, and the next run passes. The rule files are what keep the agent honest, so only the person responsible for the repo, the owner, may merge a change to them.

Without the last rule, merging is also releasing. An agent that may merge would then also be shipping to users. Keeping deploy as a separate step lets the agent merge freely while a person, or a separate process, decides when to release.

### Keep as is

- Merge only when every required status is a pass on the latest commit of the pull request. Pending, failed, error and missing all refuse.
- Read the statuses at the moment of the merge, and merge that exact commit. If a new commit arrived in between, the merge is refused.
- The pull request is up to date with its base branch, so the checks ran against the code it will merge into.
- A pull request that changes a rule file is marked for the owner, and no script or agent merges it. The rule files are the instruction files, REVIEW.md, the harness file `config/harness.yml` (the checks, the limits and the approved exceptions to linter rules), the two workflow files that post the statuses, the merge script, and the checks that act on the agent's own machine: the agent hooks with the coding tool's settings file (`.claude/`), and the git hooks (`.githooks/`).
- The merge script enforces these rules for every caller, so no agent has to remember them. The instruction file tells the agent to merge only through it. The script itself is a rule file.
- Each refusal names what stopped the merge: the status and its state, the rule file, or the unticked line.
- Merging never deploys. Deploying is a separate command, run on the main branch, and only on a commit whose checks passed.

### Set for your repo

- **Which files only the owner may merge.** List them as path patterns in the `owner_files` section of `config/harness.yml`: the files whose change would loosen a rule, such as your AGENTS.md files, REVIEW.md, the harness file itself, the agent hooks and the coding tool's settings file, and the git hooks. The starter merge script reads this list from the base branch, so a pull request cannot shorten the list that judges it. Without the last two, an agent can delete the hook that refuses it. Boswell's own list, in the excerpt below, leaves the hooks out; its weekly cleanup refuses any change to `.claude/` instead. Match them by path. Check the old path of a renamed file too, so that renaming a rule file does not slip past the rule.
- **Who merges.** Choose whether the agent merges a green pull request by itself, or stops at green and waits for a person. Boswell's agents merge their own green pull requests into feature branches, and wait for the owner's go-ahead to merge into main.

### Add your own

- **More required statuses.** Add each one to the list the merge script reads, for example a check that screenshots each changed screen.
- **Your own conditions.** The starter script has a marked place for them, with one example in comments: no database migration merges on a Friday afternoon.
- **GitHub branch protection.** GitHub's own setting that refuses a merge until named statuses pass. It enforces the same rule on GitHub's side, for people as well as scripts.
- **CODEOWNERS.** A GitHub file that names who must approve changes to which paths. It is GitHub's own way to give the rule files an owner.

### In Boswell

```ruby
# .claude/build/lib/owner_files.rb (excerpt)
module OwnerFiles
  PATTERN = Regexp.union(
    %r{(?:\A|/)(?:CLAUDE|AGENTS)\.md\z}, /\AREVIEW\.md\z/, %r{\A\.claude/rules/},
    %r{\A\.claude/build/ceilings\.yml\z}, %r{\Aconfig/rubocop/approved-disables\.yml\z}
  )
  LABEL = "owner-merges".freeze

  def refusal(number, labels, files)
    return "PR ##{number} has the label #{LABEL}: only the product owner merges it" if Array(labels).include?(LABEL)

    owned = Array(files).grep(PATTERN)
    "PR ##{number} changes #{owned.join(", ")}: only the product owner merges it (#{LABEL})" if owned.any?
  end
end
```

The `.claude/rules/` folder holds Claude Code instruction files that apply only to chosen paths, so it is matched like AGENTS.md. Boswell's merge script, `.claude/scripts/build-gh merge`, reads both statuses, counts the checklist again, calls this refusal, confirms the branch is up to date, and then asks GitHub to merge that exact commit. Every agent merges through it. The excerpts and a starter merge script are in [examples/ci-and-pull-request/merge-rules/](../examples/ci-and-pull-request/merge-rules/).

## What follows

The next chapter, [the weekly cleanup](08-weekly.md), covers the job in this column that is not part of any single change: a scheduled run that finds slow tests, dead code and numbers that drift.

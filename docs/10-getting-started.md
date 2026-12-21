# 10 · Getting started

This chapter is for a team that wants to set up its own Rails repo this way. It says which parts to build first, what the owner of the repo does once they are built, and how to keep the design honest over time. It covers no single column; it ties them together.

None of this has to be built at once. Each part is useful on its own, and each one makes the next one easier.

## The order to build in

Build the parts in three stages. Each stage protects the work of the next one.

### First: the base that every later check stands on

Every later part depends on these. The first five give the agent its rules and refuse the mistakes a script can find. The last two give the agent a written target, and do not let it stop before it reaches that target.

1. **The root instruction file and the standards index** ([03 · Instructions](03-instructions.md)). Write down the stack, the commands and the rules for every change. Start the standards documents with testing and with where logic goes. Write down what the repo already does. A new app has no habits yet, so write Rails' defaults and mark them as a proposal for the owner to change. Name in AGENTS.md only the commands and files that exist, and add a line with each later part.
2. **One command that runs every check** ([07 · CI and the pull request](07-ci-and-pull-request.md#one-command-runs-every-check)). Make it the only list of checks, run it in CI on every push, and post one status. In a new app, run `bin/rails db:migrate` once and commit `db/schema.rb` first: without it, the tests hang with no message once they run in parallel.
3. **Git hooks at commit and push** ([06 · Git hooks](06-git-hooks.md#checks-at-commit-and-push)), turned on by a setup script and by an agent hook when the session starts. Commit `config/harness.yml`, the file whose `checks` section is the list, and `bin/checks` before you turn the hooks on: the commit hook reads the list from the commit, and refuses every commit while the file is not in it.
4. **The hook that refuses unsafe commands** ([05 · Agent hooks](05-agent-hooks.md#refusing-unsafe-commands)). Without it, the agent can skip the git hooks you just added. Build it in the same week.
5. **Your first custom linter rule** ([06 · Git hooks](06-git-hooks.md#add-your-own)). Choose one mistake you do not want the agent to make, and write a rule that refuses it. The [example rules](../examples/git-hooks/checks-at-commit-and-push/custom-linter-rules/) are a starting point. One rule in place shows the whole path: the agent makes the mistake, the commit is refused, and the message says how to fix it.
6. **The acceptance checklist before any edit** ([04 · The agent's work](04-the-agents-work.md#acceptance-checklist-before-any-edit)). A [working hook](../examples/agent-hooks/acceptance-checklist-first/) refuses the first edit until the agent has written the list of results the change must deliver.
7. **The agent cannot stop until done** ([05 · Agent hooks](05-agent-hooks.md#the-agent-cannot-stop-until-done)). It comes last in this stage because it reads the checklist and the pull request's status. The [starter hook](../examples/agent-hooks/cannot-stop-until-done/) holds nobody until you fill in its `done?` method. Uncomment its three example checks: no uncommitted work, every line of the checklist ticked with proof, and the latest commit on an open pull request with no failed status. The third needs the `gh` command, signed in to GitHub.

### Next: the review and the merge

These parts check the finished change against its checklist and its rules, and decide whether it may merge. Build them in this order, because each uses the one before it.

1. **The agent tests its own work** ([04 · The agent's work](04-the-agents-work.md#the-agent-tests-its-own-work)), with a REVIEW.md, the file that says what blocks a merge.
2. **The review by a second agent** ([07 · CI and the pull request](07-ci-and-pull-request.md#review-by-a-second-agent)), which posts the second status. The stop hook's third check reads every status on the pull request, so it sees this one without a change.
3. **The merge rules** ([07 · CI and the pull request](07-ci-and-pull-request.md#merge-rules)), with the list of rule files only the owner merges.

### Later: when the repo shows the need

Build these when you see the problem they solve, not before.

- **More custom linter rules** ([06 · Git hooks](06-git-hooks.md#add-your-own)), one each time the agent repeats a mistake that a pattern in the code can show.
- **New files come from generators** ([05 · Agent hooks](05-agent-hooks.md#new-files-come-from-generators)), for a kind of file the agent has written by hand and got wrong more than once. Start from the [generator library](../examples/agent-session/generator-library/).
- **A check for repeated database queries** ([04 · The agent's work](04-the-agents-work.md#add-your-own-2)), once the app has pages that list records together with their related records. The [starter check](../examples/agent-session/agent-tests-own-work/README.md#turning-on-the-check-for-repeated-queries) fails a test when a query runs once per row.
- **Mutation testing** ([04 · The agent's work](04-the-agents-work.md#add-your-own-2)), which makes small deliberate bugs in the code to see whether a test notices. Add it when bugs get through although the tests pass. It is slow, so run it only on the lines a change touched.
- **Screen testing by an agent** ([04 · The agent's work](04-the-agents-work.md#add-your-own-2)), when changes pass every test and still look wrong or cannot be used at some screen size.
- **Numbers that only improve** ([06 · Git hooks](06-git-hooks.md#numbers-that-only-improve)), when you want to turn on a strict linter rule the code already breaks, or when a number such as test size starts to drift.
- **One agent per task** ([04 · The agent's work](04-the-agents-work.md#one-agent-per-task)), when changes grow so large that one agent loses track of the details before it finishes.
- **The weekly cleanup** ([08 · The weekly cleanup](08-weekly.md)), once the repo has enough agent-written code for slow decay to show.

### If your coding tool is not Claude Code

Only the agent hooks depend on the coding tool. The table in [the grid chapter](02-the-grid.md#other-coding-tools) names each moment and its Claude Code event; the other tools' events are still to be explored. If your tool has no matching moment, move the check to the next place it can run: a check meant for "before a tool runs" can run at commit, and the stop check's items can be checked by the merge script. They act later, but they still act.

## The owner's role

The owner is the person responsible for the repo. Once the checks run, the owner stops supervising each step and starts deciding the rules. In Boswell, that work is:

- **Write the tasks.** An issue with clear results gives the agent a clear acceptance checklist. A vague issue gives a vague one.
- **Own the rule files.** The instruction files, REVIEW.md, the harness file `config/harness.yml` (the checks, the limits and the approved exceptions), the two workflow files that post the statuses, the merge script, and the agent hooks and git hooks. Only the owner merges a change to them. (Boswell's own list leaves out the hooks; chapter [07](07-ci-and-pull-request.md#merge-rules) says why that is a gap.) An agent may propose a change; the owner decides.
- **Decide what blocks.** REVIEW.md says which problems stop a merge. The owner keeps that list short, and moves anything that is only a preference out of it.
- **Answer blockers.** When the agent records a problem only a person can solve, or reports that it is stuck, the owner answers it. The checks make these reports rare and specific.
- **Decide when to merge into main and when to deploy.** Boswell's agents merge their own green pull requests into feature branches, and wait for the owner's go-ahead to merge into main. In Boswell, deploying is a separate command, and the owner decides when to run it.
- **Turn repeated findings into checks.** When the review or the owner finds the same problem twice, the owner asks for a check that finds it earlier (principle 1 in [01 · Principles](01-principles.md)).

What the owner no longer does: tell the agent that CI failed, remind it to run the tests, or check that each line of the issue was delivered. The checks do that.

## Keeping it honest

A design like this decays if nobody looks after it. Three habits keep it working.

### The checks protect themselves

Each of these is described in its chapter. Together they mean the agent cannot switch off what judges it.

- A hook refuses commands that skip the git hooks, and commands that read secret files ([05](05-agent-hooks.md#refusing-unsafe-commands)).
- The review reads its rules from the base branch, so a pull request cannot weaken its own review ([07](07-ci-and-pull-request.md#review-by-a-second-agent)).
- A change to a rule file merges only by the owner ([07](07-ci-and-pull-request.md#merge-rules)).
- The list of recorded existing problems only shrinks, and a limit only tightens ([06](06-git-hooks.md#numbers-that-only-improve)).
- When the reviewing agent errors or gives no clear verdict, the status is a failure, never a pass.

### Upkeep

- **Fix a check that refuses good work.** A check that refuses something correct teaches the agent to look for a way around it. Treat a wrong refusal as a bug, and fix it before it repeats.
- **Shrink the instructions as checks grow.** When a check enforces a rule, the instruction can become one line that names the check. Short instructions are read more closely.
- **Keep refusal messages exact.** When an agent's next step after a refusal is not the fix the message names, rewrite the message.
- **Read the weekly cleanup's issue.** It shows where the repo is slowly getting worse, and sometimes that a rule no longer fits ([08](08-weekly.md)).

### Signs it works

Four numbers show whether the setup works. Look at how they move from month to month in your own repo; there is no right value to reach.

| Number | What it tells the owner | Where it comes from |
| --- | --- | --- |
| Rounds of fixes per change | How much the agent still gets wrong when it pushes. When it falls, the earlier checks are finding more. | The pull request's commits and their statuses on GitHub: count the commits with a `failure`. |
| How often each check stops the agent | Which mistakes keep coming back. A check that stops the agent often shows a rule to explain better, or to check earlier. A check that never stops it may not be needed. | For `ci` and `review`: the same statuses on GitHub, and the log of a failed `ci` run names the step that failed. For the agent hooks and git hooks: nothing in the starters records it, so you must add that. |
| Time from the first push until all checks pass | How long a finished change waits. It grows with slow checks and with extra rounds. | The times of the same statuses: from the first `pending` until both statuses are `success` on the last commit. |
| Problems found after merging | What every check missed. This is the number that matters most, because the other three can look good while bugs get through. | Nothing in the starters records it, so you must add that: a label on the issue. |

#### Counting the first three

This command lists every status of one pull request, oldest first. It needs the `gh` command, signed in to GitHub. Change the two names in `select` if your statuses are called something else.

```bash
repo=your-name/your-repo pr=123
gh api "repos/$repo/pulls/$pr/commits?per_page=100" --jq '.[].sha' | while read -r sha; do
  gh api "repos/$repo/commits/$sha/statuses?per_page=100" --jq '.[]
    | select(.context == "ci" or .context == "review")
    | [.created_at, .context, .state, .description] | @tsv' | sed "s/^/${sha:0:7} /"
done | sort -k2
```

For the Boswell change that [chapter 09](09-one-change.md) follows, it gives these lines. Boswell's two statuses have other names, shown here as `ci` and `review`, the commit IDs are replaced by the push each belongs to, and the clock times by the minutes and seconds since the first line:

```text
first push   0:00  ci      pending  CI jobs running
first push   0:09  review  pending  Reviewing
first push   3:00  review  failure  2 Important findings
first push   4:37  ci      error    Superseded by a newer commit
second push  4:46  review  pending  Reviewing
second push  4:47  ci      pending  CI jobs running
second push  5:48  review  success  No Important findings
second push  9:45  ci      success  All CI jobs passed
```

So this change had one round of fixes, the review stopped the agent once and CI never did, and the checks passed 9 minutes and 45 seconds after they first started. An `error` here is a run that a newer push cancelled, so it does not count as a stop. Two limits: if the agent pushed before it opened the pull request, the time starts at the pull request, because that is when CI starts; and a commit that a force push removed is no longer in the list.

#### Recording the other two

- **Refusals on the agent's machine.** Have `bin/checks` and each agent hook add one line to a file when they refuse: the date, the branch and the name of the check. An agent in a cloud session loses its disk when the session ends, so have it copy those lines into the pull request.
- **Problems found after merging.** Create a label, such as `found-after-merge`, and put it on every issue that reports a problem in merged code. Name the pull request that caused it in the issue, so you can ask which check should have found it. This command lists those issues:

  ```bash
  gh api -X GET "repos/$repo/issues" -f state=all -f labels=found-after-merge -f per_page=100 \
    --jq '.[] | [.created_at, .number, .title] | @tsv'
  ```

#### Signs you can see without counting

- The agent rarely ends its work with a failed status, an unpushed commit or an unticked line, because the hook that runs when it tries to finish does not let it.
- The review finds new kinds of problems, not the same ones again. A repeated finding is a check still to be written.
- After a refusal, the agent's next step is the fix the message named, not another command that reaches the same result.
- The owner's time goes to tasks and decisions, not to telling the agent what failed.

If these signs are missing, look at the step where the work went wrong and ask which column could have caught it first. That is usually where the next check belongs.

## What follows

This is the last chapter. To apply the blueprint with an agent, point the agent at [AGENTS.md](../AGENTS.md), which sends it to [the applying guide](agents/apply-the-blueprint.md). To help improve it, see [CONTRIBUTING.md](../CONTRIBUTING.md).

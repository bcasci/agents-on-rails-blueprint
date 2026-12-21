# 10 · Getting started

This chapter is for a team that wants to set up its own Rails repo this way. It says which parts to build first, what the owner of the repo does once they are built, and how to keep the design honest over time. It covers no single column; it ties them together.

None of this has to be built at once. Each part is useful on its own, and each one makes the next one easier.

## The order to build in

Build the parts in three stages. Each stage protects the work of the next one.

### First: the base that every later check stands on

These parts take a day or two, and every later part depends on them.

1. **The root instruction file and the standards index** ([03 · Instructions](03-instructions.md)). Write down the stack, the commands and the rules for every change. Start the standards documents with testing and with where logic goes.
2. **One command that runs every check** ([07 · CI and the pull request](07-ci-and-pull-request.md#one-command-runs-every-check)). Make it the only list of checks, run it in CI on every push, and post one status. In a new app, run `bin/rails db:migrate` once and commit `db/schema.rb` first: without it, the tests hang with no message once they run in parallel.
3. **Git hooks at commit and push** ([06 · Git hooks](06-git-hooks.md#checks-at-commit-and-push)), turned on by a setup script and by an agent hook when the session starts. Commit `config/harness.yml`, the file whose `checks` section is the list, and `bin/checks` before you turn the hooks on: the commit hook reads the list from the commit, and refuses every commit while the file is not in it.
4. **The hook that refuses unsafe commands** ([05 · Agent hooks](05-agent-hooks.md#refusing-unsafe-commands)). Without it, the agent can skip the git hooks you just added. Build it in the same week.
5. **Your first custom linter rule** ([06 · Git hooks](06-git-hooks.md#add-your-own)). Choose one mistake you do not want the agent to make, and write a rule that refuses it. The [example rules](../examples/git-hooks/checks-at-commit-and-push/custom-linter-rules/) are a starting point. One rule in place shows the whole path: the agent makes the mistake, the commit is refused, and the message says how to fix it.

### Next: the acceptance checklist, from the first edit to the merge

These parts carry the acceptance checklist through every step, and let the checks, not the agent, decide when the work is finished. Build them in this order, because each reads what the one before it wrote.

1. **The acceptance checklist before any edit** ([04 · The agent's work](04-the-agents-work.md#acceptance-checklist-before-any-edit)).
2. **The agent tests its own work** ([04 · The agent's work](04-the-agents-work.md#the-agent-tests-its-own-work)), with a REVIEW.md.
3. **The review by a second agent** ([07 · CI and the pull request](07-ci-and-pull-request.md#review-by-a-second-agent)), which posts the second status.
4. **The merge rules** ([07 · CI and the pull request](07-ci-and-pull-request.md#merge-rules)), with the list of rule files only the owner merges.
5. **The agent cannot stop until done** ([05 · Agent hooks](05-agent-hooks.md#the-agent-cannot-stop-until-done)). It reads the checklist, the pull request and both statuses, so it comes last in this stage.

### Later: when the repo shows the need

Build these when you see the problem they solve, not before.

- **New files come from generators** ([05 · Agent hooks](05-agent-hooks.md#new-files-come-from-generators)), for a kind of file the agent has written by hand and got wrong more than once.
- **Numbers that only improve** ([06 · Git hooks](06-git-hooks.md#numbers-that-only-improve)), when you want to turn on a strict linter rule the code already breaks, or when a number such as test size starts to drift.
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

- Most pull requests pass both statuses on the first or second push.
- The agent rarely ends its work with a failed status, an unpushed commit or an unticked line, because the hook that runs when it tries to finish does not let it.
- The review finds new kinds of problems, not the same ones again. A repeated finding is a check still to be written.
- After a refusal, the agent's next step is the fix the message named, not another command that reaches the same result.
- The owner's time goes to tasks and decisions, not to telling the agent what failed.

If these signs are missing, look at the step where the work went wrong and ask which column could have caught it first. That is usually where the next check belongs.

## What follows

This is the last chapter. To apply the blueprint with an agent, point the agent at [AGENTS.md](../AGENTS.md), which sends it to [the applying guide](agents/apply-the-blueprint.md). To help improve it, see [CONTRIBUTING.md](../CONTRIBUTING.md).

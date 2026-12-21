# 02 · The grid

The whole blueprint fits on one diagram. This chapter explains how to read it. The same content is in [grid.yml](../grid.yml) as data, so that an agent can read it. Each column, step, moment, box and concept has an entry there with a stable ID.

![The grid: four places where checks run, the eight steps of one change, and a weekly job](grid.svg)

## Columns: where a check runs

Each column is a place where a check can run. A check that runs further left runs earlier and closer to the agent.

| Column | What runs there | Example |
| --- | --- | --- |
| Agent session | The agent's own work, step by step, inside its coding tool. | Claude Code |
| Agent hooks | Scripts the coding tool runs automatically at set moments. They can refuse what the agent is about to do. | `.claude/hooks/`, registered in `.claude/settings.json` |
| git hooks | Scripts git runs when the agent commits or pushes, on the same machine. | `.githooks/` |
| CI and the pull request | Checks that run on a server for every push to a pull request, and the rules for merging it. | GitHub Actions |

## Rows: the steps of one change

Each row is a step in the life of one change. The agent session column lists them in order.

1. **Session starts.** The agent receives the task: an issue, a written requirement, or a prompt.
2. **Write the acceptance checklist.** Before editing any code, the agent writes the list of results the change must deliver.
3. **Build.** The agent writes the code and its tests. For a large change, it starts one agent per task. New files of chosen kinds come from generators.
4. **Check.** The agent runs the tests of what it changed, and the same code review the pull request will get. A failure sends it back to step 3. Just before the push (step 6), it runs the review again on the final commit. The full CI run, every check in the list, runs in CI after the push (step 7).
5. **Commit.** Each delivered line of the checklist is ticked, with proof.
6. **Push and open a pull request.** The pull request description carries the acceptance checklist.
7. **Wait for the checks.** If a check fails, the agent fixes the problem and pushes again. If the review finds a problem, the agent fixes it or answers it.
8. **Merge.** The pull request merges when both statuses pass: the one for the checks and the one for the review. Who may merge is a choice for each repo (chapter 07). A merge never deploys.

A weekly job runs separately, at the bottom of the grid. It is not part of any one change.

## Moments: when a check runs

Steps describe the agent's work. Moments describe when a check runs. A check runs at a moment, and one moment can come up in several steps: "before a tool runs" happens at every file edit and every shell command. The blueprint gives each moment a plain name. Because the blueprint comes from work in Claude Code, each agent hook moment also names its Claude Code event, for example "Before a tool runs · Claude Code: PreToolUse".

| Moment | Where | Claude Code event |
| --- | --- | --- |
| Session starts | Agent hooks | SessionStart |
| Before a tool runs | Agent hooks | PreToolUse |
| Agent tries to finish | Agent hooks | Stop |
| At commit | git hooks | (git's `pre-commit` hook) |
| At push | git hooks | (git's `pre-push` hook) |
| On every push to a pull request | CI | (a CI workflow) |
| On a schedule | CI | (a scheduled CI workflow) |

Editing a file is one kind of tool use, so "before a file edit" is the moment "before a tool runs", limited to the tools that write files.

### Other coding tools

Only the agent hooks column depends on the coding tool. Git hooks, CI and the pull request rules work the same for every agent. Other coding tools have their own names for these moments. Those columns are still to be explored, and contributions are welcome (see [CONTRIBUTING.md](../CONTRIBUTING.md)).

| Moment | Claude Code | Codex | Cursor | Gemini CLI |
| --- | --- | --- | --- | --- |
| Session starts | SessionStart | To be explored | To be explored | To be explored |
| Before a tool runs | PreToolUse | To be explored | To be explored | To be explored |
| Agent tries to finish | Stop | To be explored | To be explored | To be explored |

A tool with no matching event can still use the blueprint. The repo's setup script (in Rails, `bin/setup`) points git to the repo's hooks, the same checks run in the commit hook instead, and the pull request checks stop unfinished work from merging.

## The boxes

Each box says what happens at that place and moment. Grey text names an example tool. A dashed box marks where you can add your own check. Red text marks what stops the agent; green text marks a result that CI posts on the pull request.

The arrows show the order. A dashed arrow from the agent session to another column means the agent's step triggers the check there: committing runs the commit hook, pushing runs the push hook and CI. The line on the far left, "fix and retry", is the loop back to building when a check fails.

## The loop that keeps the agent working

The "Tries to finish" box is the center of the design. Each time the agent tries to end its work, a hook checks five things in order: uncommitted work, an unticked line on the acceptance checklist, a missing pull request, a latest commit that is not pushed, and a failed status. If any of them remains, the hook refuses and tells the agent what to do next. The agent goes back to work.

If the checks on the pull request are still running, the agent may stop and wait for them. Boswell's agents run where GitHub's results reach the session as an event, so the result starts the agent again. Where your coding tool cannot do that, a person or the merge script picks up the result instead.

So the agent does not decide that it is finished. The checks do.

## The concepts on the grid

Each box holds one or more concepts. A concept is one idea of the blueprint, with three parts: what to keep as is, what to set for your repo, and where to add your own. Each concept has one chapter. The middle column of the table gives the box's label as it appears in the diagram, with its column.

| Concept | Box where it acts | Chapter |
| --- | --- | --- |
| Instructions the agent reads first | Agent session: 1 · Session starts | [03 · Instructions](03-instructions.md) |
| Acceptance checklist before any edit | Agent hooks: Before a file edit | [04 · The agent's work](04-the-agents-work.md) |
| One agent per task | Agent session: 3 · Build | [04 · The agent's work](04-the-agents-work.md) |
| The agent tests its own work | Agent session: 4 · Check | [04 · The agent's work](04-the-agents-work.md) |
| Refusing unsafe commands | Agent hooks: Before a tool runs | [05 · Agent hooks](05-agent-hooks.md) |
| New files come from generators | Agent hooks: Before a tool runs | [05 · Agent hooks](05-agent-hooks.md) |
| The agent cannot stop until done | Agent hooks: Tries to finish | [05 · Agent hooks](05-agent-hooks.md) |
| Checks at commit and push | git hooks: pre-commit, pre-push | [06 · Git hooks](06-git-hooks.md) |
| Numbers that only improve | git hooks: pre-commit; CI: On push: checks | [06 · Git hooks](06-git-hooks.md) |
| One command runs every check | CI: On push: checks | [07 · CI and the pull request](07-ci-and-pull-request.md) |
| Review by a second agent | CI: On push: review | [07 · CI and the pull request](07-ci-and-pull-request.md) |
| Merge rules | CI: Results on the PR; Agent session: 8 · Merge | [07 · CI and the pull request](07-ci-and-pull-request.md) |
| Weekly cleanup | CI: Every week, separately | [08 · The weekly cleanup](08-weekly.md) |

## What follows

The chapters after this one follow the columns of the grid from left to right, starting with [the instructions the agent reads when its session starts](03-instructions.md). Chapter [09](09-one-change.md) then follows one change through every column, and chapter [10](10-getting-started.md) says where to start in your own repo.

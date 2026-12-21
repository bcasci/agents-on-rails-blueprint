# Rule: the agent cannot stop until done

This rule belongs to [The agent cannot stop until done](../../../docs/05-agent-hooks.md#the-agent-cannot-stop-until-done). Start from [the starter hook](stop-until-done.rb), or build it in your repo's language, as a hook that runs each time the agent tries to finish. Then run every case in [cases.yml](cases.yml) through it; each must give the expected answer.

## What the hook receives

The hook reads the state of the change, from git, from the state file the agent's task wrote when it started, and from the pull request on GitHub (or your code host):

| Field | Meaning | Finished value |
| --- | --- | --- |
| `working_on_a_change` | A state file says the agent is working on a change in this branch. | (no default; every case gives it) |
| `other_work_running` | A second agent or a long command that the agent started is still running, and its end will wake the agent. | `false` |
| `blocker_recorded` | The agent recorded a problem that only a person can solve, and reported it. | `false` |
| `uncommitted_files` | Files changed and not committed. | `[]` |
| `checklist` | The acceptance checklist: how many lines are ticked with proof, and how many are not. | `{ticked: 1 or more, unticked: 0}` |
| `pull_request` | `none`, `open`, `closed` or `merged`. | `open` |
| `latest_commit_pushed` | The pull request's latest commit is the agent's latest commit. | `true` |
| `statuses` | Each required status on that commit, by name (`ci` and `review`, as in the starters of [chapter 07](../../../docs/07-ci-and-pull-request.md)): `success`, `pending`, `failure`, or `missing` when not posted yet. | all `success` |
| `continuing_after_refusal` | The agent is trying to finish right after this hook refused it. Claude Code passes this as `stop_hook_active`. | `false` |
| `previous_refusal` | The last refusal: its message, the commit it was given on, and how many times in a row it was given. | none |

A case in cases.yml lists only the fields that differ from their finished values.

## What it decides

The hook answers **allow** (the agent may stop) or **refuse** (the agent must continue), with a message.

First, it allows without checking anything when:

1. the agent is not working on a change (no state file), so a session that only answers a question is never held; the same goes for an input the hook cannot read, because a refusal it cannot explain would hold the agent in a loop;
2. other work the agent started is still running; its end wakes the agent, and the hook runs again then.

Then it finds the first unfinished item, in this order, and refuses with that item's message:

1. **Uncommitted files**: "Commit or remove the uncommitted changes: `<files>`."
2. **The acceptance checklist**: an unticked line, or no ticked line at all: "The acceptance checklist is not finished: `<what is missing>`. Tick each line with its proof, or record the blocker."
3. **No pull request**: "Push the branch and open the pull request."
4. **A closed pull request** (closed without merging): "The pull request is closed: reopen it, or record the blocker."
5. **The latest commit is not on the pull request**: "Push: your latest commit is not on the pull request."
6. **A failed status**: "`<status>` failed: fix what it reports, commit, and push." A failed status counts before one still pending, so a failed review while the other checks run is work to do now.

These states end the check with **allow**:

- **Merged**: the pull request is merged, and items 1 and 2 are finished. The work is done. This is checked right after "no pull request", so items 4 to 6 are not checked.
- **Waiting**: every status that is not `success` is `pending` or `missing`, and nothing above is unfinished. The result arrives later and wakes the agent.
- **Finished**: every item is finished and every status is `success`.
- **Blocker recorded**: when a blocker is recorded, the hook still runs the checks above (so it can tell a merged pull request), and then allows whatever they find.

## Repeated refusals

A refusal repeats when the agent is continuing after a refusal, the message is the same, and the agent's latest commit is the same commit. The hook counts repeats in a row:

- the first and second time: refuse with the item's message;
- the third time: refuse with the stuck message: "Stuck: this step was refused three times with no new commit: `<message>`. Report what you tried and what stops you, record it as a blocker, then stop.";
- the fourth time: allow.

A new commit, a different message, or a fresh attempt to finish (not right after a refusal) starts the count again at one. The limit of three is the value Boswell uses; set your own.

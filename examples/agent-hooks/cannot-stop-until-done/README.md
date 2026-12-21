# The agent cannot stop until done

Examples for the concept in [chapter 05](../../../docs/05-agent-hooks.md#the-agent-cannot-stop-until-done).

- [RULE.md](RULE.md): the rule in plain sentences: what the hook receives, the order of its checks, when it lets the agent stop, and the messages it gives.
- [cases.yml](cases.yml): example states of a change with the expected answer for each. Run every one through your hook.
- [stop-until-done.rb](stop-until-done.rb): a working starter of the hook, in Ruby, with one method left to you, `done?`. See below.
- [boswell-check-done.rb](boswell-check-done.rb): an excerpt of Boswell's script that finds the first unfinished item. The hook runs it, and the agent can run it too.
- [boswell-stop-done-loop.rb](boswell-stop-done-loop.rb): an excerpt of Boswell's hook: when it lets the agent stop, and how it counts repeated refusals.
- [settings.json](settings.json): how Claude Code registers the hook. The timeout of 60 seconds leaves room for a call to GitHub; raise it if your `done?` needs longer. There is no `|| exit 2`, because a crashed hook that refused would never let the agent stop.

## The starter: you write `done?`

Copy `stop-until-done.rb` to `.claude/hooks/` and register it with `settings.json`. It works at once, but holds nobody: its method `done?` is a stub that returns true, because only you can say what "done" means in your repo.

Inside `done?`, three real checks are commented out: no uncommitted work, every line of the acceptance checklist ticked with its proof, and the latest commit on an open pull request with no failed status. Uncomment the ones you want, or write your own. A check that finds unfinished work returns `unfinished("<what is unfinished, and what to do next>")`, and the agent goes back to work with that message.

The hook acts on a branch once its checklist file exists, `tmp/changes/<branch>/checklist.md`. That is the file [the acceptance checklist hook](../acceptance-checklist-first/) makes the agent write before its first edit. An agent records a blocker by writing `blocker.md` beside it.

## Which of the 20 cases the starter covers

| Cases in cases.yml | Covered by |
| --- | --- |
| 5: not working on a change, other work still running, statuses still running, everything finished, a merged pull request | The starter as it is. It allows all five. |
| 1: a recorded blocker | The starter as it is. It matters once `done?` can answer no. |
| 5: repeated refusals | The starter's own count, whatever your `done?` refuses. These cases use a failed status, so running them needs the third example. |
| 2: uncommitted files | Left to you: uncomment the first example. |
| 2: an unticked line, nothing ticked | Left to you: uncomment the second example. |
| 5: no pull request, a closed one, a commit not pushed, a failed status, a failed review | Left to you: uncomment the third example. It needs the `gh` command, signed in to GitHub. |

`test/stop_hook_test.rb` runs all 20 cases with the three examples uncommented, and a stand-in for `gh`. It also runs the starter as shipped, and with a `done?` that returns false.

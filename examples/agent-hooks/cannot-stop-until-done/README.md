# The agent cannot stop until done

Examples for the concept in [chapter 05](../../../docs/05-agent-hooks.md#the-agent-cannot-stop-until-done).

- [RULE.md](RULE.md): the rule in plain sentences: what the hook receives, the order of its checks, when it lets the agent stop, and the messages it gives.
- [cases.yml](cases.yml): example states of a change with the expected answer for each. Run every one through the hook you build.
- [boswell-check-done.rb](boswell-check-done.rb): an excerpt of Boswell's script that finds the first unfinished item. The hook runs it, and the agent can run it too.
- [boswell-stop-done-loop.rb](boswell-stop-done-loop.rb): an excerpt of Boswell's hook: when it lets the agent stop, and how it counts repeated refusals.
- [settings.json](settings.json): how Claude Code registers the hook. The long timeout leaves room for the calls to GitHub.

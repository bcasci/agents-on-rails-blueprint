# Refusing unsafe commands

Examples for the concept in [chapter 05](../../../docs/05-agent-hooks.md#refusing-unsafe-commands).

- [RULE.md](RULE.md): the rule in plain sentences: what the hook receives, what it refuses, and the message it gives.
- [cases.yml](cases.yml): example commands with the expected answer for each. Run every one through the hook you build.
- [boswell-pre-bash-guard.rb](boswell-pre-bash-guard.rb): an excerpt of Boswell's hook, with its patterns. It does not pass every case; its first lines say which, and why.
- [settings.json](settings.json): how Claude Code registers the hook and refuses the secret files outright.

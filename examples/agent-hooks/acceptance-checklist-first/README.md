# Acceptance checklist before any edit

Examples for the concept explained in [chapter 04](../../../docs/04-the-agents-work.md#acceptance-checklist-before-any-edit).

| File | What it is |
| --- | --- |
| [RULE.md](RULE.md) | The exact rule the hook applies before a file edit: what it receives, what it decides, and its message. |
| [cases.yml](cases.yml) | Example inputs with the expected decision for each. Build the hook in your repo's language until every case passes. |
| [settings.json](settings.json) | How to register the hook in Claude Code, so it runs before each tool that writes a file. |
| [acceptance-checklist.template.md](acceptance-checklist.template.md) | The checklist as it appears in a pull request description, with blanks to fill. |
| [boswell-pre-edit-done-criteria.rb](boswell-pre-edit-done-criteria.rb) | Boswell's hook, shortened. |
| [boswell-done-count.sh](boswell-done-count.sh) | Boswell's script that counts ticked and unticked lines. Later checks run it before a push, before the agent may finish, and in CI. |

# Acceptance checklist before any edit

Examples for the concept explained in [chapter 04](../../../docs/04-the-agents-work.md#acceptance-checklist-before-any-edit).

| File | What it is |
| --- | --- |
| [RULE.md](RULE.md) | The exact rule the hook applies before a file edit: what it receives, what it decides, and its message. |
| [cases.yml](cases.yml) | Example inputs with the expected decision for each. The starter gives the expected answer for all 13, in `test/acceptance_checklist_hook_test.rb`. If you build the hook in another language, run them through yours. |
| [pre-edit-acceptance-checklist.rb](pre-edit-acceptance-checklist.rb) | A working starter of the hook, in Ruby. Three parts are marked "SET FOR YOUR REPO": when a change is in progress, where the checklist is stored, and the lines you require on every checklist. |
| [settings.json](settings.json) | How to register the hook in Claude Code, so it runs before each tool that writes a file. |
| [acceptance-checklist.template.md](acceptance-checklist.template.md) | The checklist as it appears in a pull request description, with blanks to fill. |
| [acceptance-checklist.example.md](acceptance-checklist.example.md) | The same checklist filled in, from the real change that [chapter 09](../../../docs/09-one-change.md) follows, with a proof beside each ticked line. |
| [boswell-pre-edit-done-criteria.rb](boswell-pre-edit-done-criteria.rb) | Boswell's hook, shortened. |
| [boswell-done-count.sh](boswell-done-count.sh) | Boswell's script that counts ticked and unticked lines. Later checks run it before a push, before the agent may finish, and in CI. |

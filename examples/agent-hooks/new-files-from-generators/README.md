# New files come from generators

Examples for the concept in [chapter 05](../../../docs/05-agent-hooks.md#new-files-come-from-generators). This concept has no rule with example inputs; the hook is short, and the list of kinds of files is the part each repo writes.

Working code to copy:

- [pre-write-generators.rb](pre-write-generators.rb): the hook. It reads the `generators` section of `config/harness.yml` and refuses a new file of a listed kind, with the generator to run and why.
- [settings.json](settings.json): how Claude Code registers the hook for the tools that write files.
- [The generator library](../../agent-session/generator-library/): generators for a model, a test file and a custom linter rule, and the check that fails while a mark remains.

How Boswell does it:

- [boswell-create-blocks.yml](boswell-create-blocks.yml): an excerpt of Boswell's list of the kinds of files that must come from a generator. Adding a kind is a new entry, with no code change.
- [boswell-pre-edit-create-block.rb](boswell-pre-edit-create-block.rb): an excerpt of the hook that reads the list and refuses a new file of a listed kind.
- [boswell-model_test.rb.tt](boswell-model_test.rb.tt): an excerpt of a generator template. Each `TODO(boswell-gen)` line marks a decision the agent must still make.
- [boswell-generator_todo_check.rb](boswell-generator_todo_check.rb): the check that fails while any marker remains. Boswell runs it with its other checks, so a forgotten marker stops the change at commit and in CI.

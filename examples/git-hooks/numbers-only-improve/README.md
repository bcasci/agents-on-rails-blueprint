# Numbers that only improve: examples

The examples for [Numbers that only improve](../../../docs/06-git-hooks.md#numbers-that-only-improve).

| File | What it is |
| --- | --- |
| [RULE.md](RULE.md) | The rule in plain sentences: what the check receives, what it decides, and what it says. |
| [cases.yml](cases.yml) | Example inputs with the expected decision and message. A check built from RULE.md should give every expected result. |
| [boswell-rubocop.yml](boswell-rubocop.yml) | How Boswell records existing linter problems, with RuboCop's own todo file, so only new problems fail. |
| [boswell-test-ratio-check.rb](boswell-test-ratio-check.rb) | Boswell's limit on lines of test per line of code, and the file that holds the limit. |
| [boswell-ceilings.yml](boswell-ceilings.yml) | Boswell's limits on the length of chosen files. Only the owner may raise one. |

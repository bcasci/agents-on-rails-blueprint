# Numbers that only improve: examples

The examples for [Numbers that only improve](../../../docs/06-git-hooks.md#numbers-that-only-improve).

| File | What it is |
| --- | --- |
| [RULE.md](RULE.md) | The rule in plain sentences: what the check receives, what it decides, and what it says. |
| [cases.yml](cases.yml) | Example inputs with the expected decision and message. A check built from RULE.md should give every expected result. |
| [check-limits](check-limits) | A starter check, in plain Ruby with no gems. Save it as `bin/check-limits` and add it as a `ci` step. It measures lines of test per line of code, compares it with the `limits` section of `config/harness.yml`, and fails when the number is past its limit. When a change loosens a limit it prints a note, because only the owner merges that change. It does not cover the first part of the rule, recorded existing problems. Marked places take your own measurement, with test coverage in comments, and your own way for the owner to approve. `test/check_limits_test.rb`, at the root of this repo, runs every case of cases.yml about limits against it. |
| [boswell-rubocop.yml](boswell-rubocop.yml) | How Boswell records existing linter problems, with RuboCop's own todo file, so only new problems fail. |
| [boswell-test-ratio-check.rb](boswell-test-ratio-check.rb) | Boswell's limit on lines of test per line of code, and the file that holds the limit. |
| [boswell-ceilings.yml](boswell-ceilings.yml) | Boswell's limits on the length of chosen files. Only the owner may raise one. |

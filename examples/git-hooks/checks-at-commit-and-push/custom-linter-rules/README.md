# Custom linter rules: five working examples

The examples for "Your custom linter rules" in [Checks at commit and push](../../../../docs/06-git-hooks.md#checks-at-commit-and-push). They are ideas for rules of your own, based on rules in Boswell and made general. Each file sits at the path it has in a Rails repo, so you can copy the ones you want. [agents-on-rails-example](https://github.com/bcasci/agents-on-rails-example) runs all five.

| Rule | It refuses | Its document |
| --- | --- | --- |
| [Custom/NoValidateFalse](lib/rubocop/cop/custom/no_validate_false.rb) ([test](test/lib/rubocop/cop/custom/no_validate_false_test.rb)) | `save(validate: false)`, which skips every validation | [models.md](docs/standards/models.md) |
| [Custom/NoDataChangeInMigration](lib/rubocop/cop/custom/no_data_change_in_migration.rb) ([test](test/lib/rubocop/cop/custom/no_data_change_in_migration_test.rb)) | writing rows in a migration | [migrations.md](docs/standards/migrations.md) |
| [Custom/NoSleepOrSkipInTest](lib/rubocop/cop/custom/no_sleep_or_skip_in_test.rb) ([test](test/lib/rubocop/cop/custom/no_sleep_or_skip_in_test_test.rb)) | `sleep` and `skip` in a test | [testing.md](docs/standards/testing.md) |
| [custom-no-literal-text](.herb/rules/custom-no-literal-text.mjs) ([test](test/herb/custom_herb_rules_test.rb)) | text typed into a view, instead of a translation | [views.md](docs/standards/views.md) |
| [custom-no-conditional-in-output-tag](.herb/rules/custom-no-conditional-in-output-tag.mjs) ([test](test/herb/custom_herb_rules_test.rb)) | `if`, `unless` or `case` in `<%= %>` | [views.md](docs/standards/views.md) |

## How they are loaded

**The Ruby rules** are RuboCop rules, which RuboCop calls cops. [.rubocop_custom.yml](.rubocop_custom.yml) lists them and says which folders each one checks. One entry in your linter's own settings loads that file:

- RuboCop: `inherit_from`, as in [.rubocop.yml](.rubocop.yml).
- StandardRB, which runs on RuboCop: `extend_config`, as in [.standard.yml](.standard.yml).

Rails must not load them. In `config/application.rb`, add `rubocop` to the folders that `config.autoload_lib` ignores: `config.autoload_lib(ignore: %w[assets rubocop tasks])`. Without it, the app fails when it loads all its code, as it does in production.

**The ERB rules** are for [Herb](https://herb-tools.dev), a linter for ERB templates that runs on Node. Herb loads every `.mjs` file in `.herb/rules/` by itself. [.herb.yml](.herb.yml) holds its settings. Herb's documentation shows rules that import its package. That works only where the package is installed in the repo. These rules import nothing, so they also work when `npx` fetches Herb, which is how Boswell runs it.

## Keep as is

- **The message names the fix, then the document that gives the reason.** The agent reads the message at the moment it made the mistake, so the message must be enough to act on.
- **Each rule has a test** with code it must refuse and code it must accept. A rule that refuses good code teaches people to switch it off.
- **Each rule says which folders it checks.** `sleep` is wrong in a test and can be right in a job.

## Set for your repo

- The name `Custom`. Your team's or app's name works too. Change it in the rule files, the tests and the settings together.
- The folders in `.rubocop_custom.yml`, such as `spec/` if you use RSpec.
- `ALLOWED_WORDS` in `custom-no-literal-text.mjs`: replace `YourProduct`, there and in the test.
- The documents. Move their rules into the standards you have, and keep the paths in the messages right.

## Add your own

Start from a mistake the agent has made more than once, where the code itself shows the mistake.

1. Write the rule in its standard, with the reason.
2. Write the test, with the code the agent wrote and the code you want.
3. Copy the rule here that is closest to yours, and change it until the test passes. `ruby-parse` (from the `parser` gem) prints how RuboCop sees a line of Ruby, which is what a rule's pattern matches.
4. For a Ruby rule, add its file and its entry to `.rubocop_custom.yml`.
5. If old code already breaks the rule, record those places instead of weakening the rule: see [Numbers that only improve](../../../../docs/06-git-hooks.md#numbers-that-only-improve).

## When a rule must be broken

Sometimes the code is right and the rule does not fit. Then the owner can approve an exception: one file may break one rule until a date. It takes two parts, in one pull request:

1. In the file, the comment that the linter obeys:

   ```ruby
   customer.save(validate: false) # rubocop:disable Custom/NoValidateFalse
   ```

   In a template, the comment goes at the end of the line: `<%# herb:disable custom-no-literal-text %>`.
2. In `config/harness.yml`, the approval. Only the owner merges a change to that file:

   ```yaml
   exceptions:
     - check: Custom/NoValidateFalse
       subject: lib/tasks/import.rake
       reason: The old system has customers with no name. The import is removed in February.
       until: 2027-03-01
   ```

[check-exceptions](../check-exceptions), run in CI, fails when the comment has no such entry. After the end date it fails again and names the exception, until someone fixes the code or the owner renews the entry. No entry can approve a comment that turns off every rule at once, such as `rubocop:disable all`.

The check reads comments. It does not see a rule turned off in the linter's settings, such as `Enabled: false` in `.rubocop_custom.yml`. To close that gap, add `.rubocop_custom.yml` and `.herb.yml` to `owner_files` in `config/harness.yml`; then a new custom rule needs the owner too.

## What these rules do not do

- They read one file and see only what is written there. SQL held in a variable, or a write inside a method the migration calls, passes.
- They cannot stop a comment that turns them off (`rubocop:disable`, `herb:disable`). A separate check does that: see "When a rule must be broken" below.

## Run the tests

They need the `rubocop` gem, and Node for the Herb rules.

```bash
ruby test/lib/rubocop/cop/custom/no_validate_false_test.rb
ruby test/herb/custom_herb_rules_test.rb
```

In a Rails repo, `bin/rails test` runs them with the other tests.

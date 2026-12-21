# A generator library that cites your rules

Working generators to copy or learn from, for [New files come from generators](../../../docs/05-agent-hooks.md#new-files-come-from-generators). Each one makes a file that already has the parts that never change, shows the rules the file must follow, and marks each decision the agent must still make. They use Rails' own generator classes and need no gem. Every file here sits at the path it has in a Rails repo.

```bash
bin/rails generate custom:model Order customer:references total_cents:integer
bin/rails generate custom:test_file Orders --type=controller
bin/rails generate custom:linter_rule NoDefaultScope --rule='docs/standards/models.md#scopes'
```

The first command makes `app/models/order.rb`, its test file and its migration. Rails' own generator makes the migration. With `--plain` it makes a plain Ruby class with no table, and its test. The model starts like this:

```ruby
class Order < ApplicationRecord
  # Rule: docs/standards/models.md#associations
  belongs_to :customer
  # TODO(generator): add each other association like this one, or delete this example.
  # has_many :notes, dependent: :destroy

  # Rule: docs/standards/models.md#validations
  # TODO(generator): write one validation for each thing that must always be true of the data.
  # validates :total_cents, presence: true
end
```

## A citation that cannot go stale

`rule` is an optional method of the base class. It takes a citation, written as the document's path, `#`, and the rule's ID:

```ruby
class ModelGenerator < Base
  rule "docs/standards/models.md#scopes"
end
```

The ID is a custom anchor on the line above the rule in the document: `<a name="scopes"></a>`. The base class looks up every citation before the generator writes its first file. If the document or the ID does not exist, it raises an error and writes nothing:

```text
Rule not found: "docs/standards/models.md#scope". docs/standards/models.md has no rule with the ID "scope". Its IDs: associations, validations, scopes, callbacks. Fix the citation, or add the rule to the document. No file was written.
```

A generator that calls no `rule` works the same as any Rails generator. A template shows a citation with `<%= cite "scopes" %>`.

## What is here

- [lib/generators/custom/base.rb](lib/generators/custom/base.rb): the base class, with `rule` and `cite`. [rule_citation.rb](lib/generators/custom/rule_citation.rb) looks up one citation.
- [model/](lib/generators/custom/model/): the model generator and its template.
- [test_file/](lib/generators/custom/test_file/): the test file generator, for models, plain classes and controllers. Each marked blank is a test that fails until someone writes it.
- [linter_rule/](lib/generators/custom/linter_rule/): makes a [custom linter rule](../../../docs/06-git-hooks.md#checks-at-commit-and-push), its test, and its entry in `.rubocop_custom.yml`. The generated test needs a base class named `CustomCopTestCase` in `test/lib/rubocop/custom_cop_test_case.rb`; [the example repo has one](https://github.com/bcasci/agents-on-rails-example/blob/main/test/lib/rubocop/custom_cop_test_case.rb).
- [bin/check-generator-todos](bin/check-generator-todos): the check that fails while a mark remains, with the file and line of each one.
- [docs/standards/](docs/standards/): an example of a models document and a testing document, with an ID on each rule.
- [test/lib/generators/custom/](test/lib/generators/custom/): the tests of the generators.

## To use it in your repo

1. Copy the folders, and replace the rules in `docs/standards/` with yours. Rename `Custom` if you like.
2. Add `generators` to the `ignore` list of `config.autoload_lib` in `config/application.rb`, so the app does not load the generators.
3. Add the check to `config/harness.yml`. At commit it reads the changed files, and in CI every file:

   ```yaml
   - name: generator-todos
     command: bin/check-generator-todos
     files: ["*", ".*"]
     when: [commit, ci]
   ```

4. List the kinds of files under `generators` in `config/harness.yml`, and add [the hook that refuses a hand-written one](../../agent-hooks/new-files-from-generators/).

To add a generator, make a class that inherits from `Custom::Generators::Base`, name its rules, and write its template. Put in the template what never changes, and a comment that starts with `TODO(generator):` wherever the agent must decide.

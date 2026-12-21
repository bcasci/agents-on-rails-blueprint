# Conventions for writing this repo

This note is for anyone writing a chapter or an example, person or agent. An agent reads [the maintaining guide](agents/maintain-this-repo.md) first. Several chapters are written at the same time, so they must follow the same names, paths and layout. `ruby bin/check-blueprint` checks most of the rules below; CI runs it on every pull request, and a pull request merges only when it passes.

## Source of truth

[grid.yml](../grid.yml) is the source of truth for every ID, name and path. When a chapter and grid.yml disagree, the chapter is wrong. Do not rename an ID unless the same pull request renames it everywhere: grid.yml, [grid.svg](grid.svg), every chapter and every example folder.

The IDs in use:

| Kind | IDs |
| --- | --- |
| Columns | `agent-session`, `agent-hooks`, `git-hooks`, `ci-and-pull-request` |
| Steps | `1` to `8`, and `weekly` |
| Moments | `session-starts`, `before-a-tool-runs`, `agent-tries-to-finish`, `at-commit`, `at-push`, `on-pull-request-push`, `on-schedule` |
| Chapters | `principles`, `the-grid`, `instructions`, `the-agents-work`, `agent-hooks`, `git-hooks`, `ci-and-pull-request`, `weekly`, `one-change`, `getting-started` |
| Concepts | `instructions-first`, `acceptance-checklist-first`, `one-agent-per-task`, `agent-tests-own-work`, `refuse-unsafe-commands`, `new-files-from-generators`, `cannot-stop-until-done`, `checks-at-commit-and-push`, `numbers-only-improve`, `one-command-runs-every-check`, `review-by-second-agent`, `merge-rules`, `weekly-cleanup` |
| Boxes | the `boxes` list in grid.yml; in the SVG each is a group with `id="box-<id>"` |

## File paths

| What | Path |
| --- | --- |
| A chapter | the `path` grid.yml gives it, for example `docs/05-agent-hooks.md` |
| The chapter template | [docs/templates/chapter.md](templates/chapter.md) |
| The diagram | `docs/grid.svg` |
| The terms list | `docs/terms.md` |
| Examples for a concept | `examples/<column id>/<concept id>/` |
| A rule with example inputs | `examples/<column id>/<concept id>/RULE.md` and `cases.yml` in the same folder |
| The self-check | `bin/check-blueprint`, with its tests in `test/check_blueprint_test.rb` |

The generators for `new-files-from-generators` are the one exception: the agent runs them in its session, so they are in `examples/agent-session/generator-library/`.

The column of a concept is its `column` in grid.yml. For example, the examples for refusing unsafe commands go in `examples/agent-hooks/refuse-unsafe-commands/`.

## Writing a chapter

1. Copy [the chapter template](templates/chapter.md) to the chapter's path.
2. Change the chapter's `status` in grid.yml from `planned` to `written`.
3. Replace "(coming soon)" in the README's reading list with a link to the chapter.
4. Write one section for each concept that grid.yml assigns to the chapter.
5. Run `ruby bin/check-blueprint`.

### The heading layout of a concept section

Each concept section has this layout, with these exact headings:

```markdown
## <concept name, exactly as in grid.yml>
<!-- concept: <concept id> -->

**When it acts:** <moment plain name> · Claude Code: <event>.

<what it does>

### The mistake it prevents
### Keep as is
### Set for your repo
### Add your own
### In Boswell
```

The `<!-- concept: ... -->` line ties the section to grid.yml. The self-check confirms that every concept of a written chapter has a section, and that each section has all five headings in this order.

Chapters 01, 02, 09 and 10 are not concept chapters. They have no concept sections, and can use their own headings.

## Names of moments

Always name a moment by its plain name first, then its Claude Code event: "before a tool runs (Claude Code: PreToolUse)". Do not use the Claude Code event name alone. Use only the moments listed in grid.yml. For other coding tools, write "To be explored"; do not guess their event names.

## Terms

Use the terms in [docs/terms.md](terms.md) with the meaning given there. Define a term the first time a chapter uses it, in a short clause, and add any new term to the terms list in the same pull request.

Say "acceptance checklist", never `done list`. Boswell's own file names, such as `pre-edit-done-criteria.rb`, and the `## Done` heading in its pull requests stay as they are inside excerpts. The terms list has a section of words we do not use; the self-check fails when one appears outside a code block or inline code.

## Writing style

- Plain words and full sentences that say who does what and when. No jargon and no compressed labels.
- Short paragraphs. Lead each section with its point.
- The readers are people, different AI models and different coding tools. Do not assume the reader uses Claude Code.
- Describe Boswell as the example it is: "Boswell does X". Do not present it as the only way.
- Never say the blueprint solves every repo's problems. Each repo does the last part of the work itself.

## Examples

Each folder under `examples/<column id>/<concept id>/` holds one or more of these forms. Pick the form that explains the part best.

| Form | File | Used for |
| --- | --- | --- |
| Short excerpt from Boswell | `boswell-<name>.<ext>`, with a first-line comment naming its path in Boswell | How a part looks in practice |
| Template with blanks | `<name>.template.md` (or the file's own extension), each blank written as `[FILL: what goes here]` | Instruction files such as AGENTS.md or REVIEW.md |
| Filled-in template | `<name>.example.md` | What a template looks like once an agent has filled it in |
| Working starter | `<name>.<ext>`, such as `stop-until-done.rb`, with a test in `test/` | A script the reader copies and then sets for their repo. Mark each part they set |
| Configuration snippet | `<name>.<ext>`, such as `settings.json` or `ci.yml` | Registering hooks, pointing git at the hooks folder, a CI workflow |
| Rule with example inputs | `RULE.md` and `cases.yml` | Only the four rules with exact behavior |
| Folder guide | `README.md` | One or two sentences per file in the folder |

### Excerpts from Boswell

- Keep each excerpt under 30 lines. Cut to the part that shows the idea.
- Remove names of customers, tenants, products and people, issue and pull request numbers, and internal dates.
- Keep Boswell's own file names and words inside the excerpt, even where the blueprint uses another term.

### Rules with example inputs

Only four concepts have one: `refuse-unsafe-commands`, `acceptance-checklist-first`, `cannot-stop-until-done` and `numbers-only-improve`. Their folder is the concept's `rule_with_examples` in grid.yml.

`RULE.md` states the rule in plain sentences: what the check receives, what it decides, and what message it gives. `cases.yml` lists examples in this shape:

```yaml
rule: <one sentence naming the rule>
cases:
  - name: <short description of the case>
    input:
      <whatever the check receives, such as a command or a file's contents>
    expected:
      <the decision, such as allow or refuse, and the message when it refuses>
```

Every case needs a `name`, an `input` and an `expected`. The self-check parses every `cases.yml` and fails when one is missing.

## What the self-check confirms

`bin/check-blueprint` decides pass or fail with no AI model. When you change it, add a test to `test/check_blueprint_test.rb` and run `ruby test/check_blueprint_test.rb`. It confirms that:

- grid.yml is well formed, and every ID it refers to exists;
- every box in grid.yml has a group with the same ID in grid.svg, showing the box's label, and the SVG has no box that grid.yml lacks;
- every written chapter exists, is linked from the README, and has a section with all five headings for each of its concepts; every concept section belongs to that chapter;
- every chapter file in `docs/` is listed in grid.yml;
- the grid chapter names every concept;
- every term on the terms list has a definition, and no word from the "do not use" list appears outside a code block;
- every relative link in a Markdown file points to a file that exists;
- every `cases.yml` parses and gives each case a name, an input and an expected result; a written chapter's rule folder exists and has both files;
- every entry in deliverables.yml has paths or an issue number, every path is a file, and `.github/workflows/check.yml` runs every listed test in `test/`; once VERSION reaches the list's version, no entry still has an issue number.

## Tests of the starter checks runner

The starter `checks` runner, `harness.yml` and `ci.rb` in `examples/ci-and-pull-request/one-command-runs-every-check/`, and the git hooks in `examples/git-hooks/checks-at-commit-and-push/` that call it, are working code. `test/checks_runner_test.rb` commits, pushes and runs `bin/ci`, whole and one group at a time, in a throwaway repo to prove them, and CI runs it. When you change any of them, run `ruby test/checks_runner_test.rb`. It needs the activesupport gem (`gem install activesupport`) for Rails' `bin/ci`.

## Tests of the example linter rules

The rules in `examples/git-hooks/checks-at-commit-and-push/custom-linter-rules/` are working code too. Each file sits at the path it has in a Rails repo. `test/custom_linter_rules_test.rb` runs the tests that ship with them, then runs RuboCop, StandardRB and Herb on code that breaks each rule. It needs the rubocop and standard gems, and Node. The example repo has the same rules: when you change one here, change it there.

The starter `check-exceptions`, beside that folder, reads the comments that turn these rules off. `test/check_exceptions_test.rb` runs it in a throwaway repo with the rules, and needs the same gems and Node.

## Tests of the starter agent hooks and the generator library

These are working code too:

- `test/agent_hooks_test.rb` runs the starter hooks in `examples/agent-hooks/refuse-unsafe-commands/` (with every case in its `cases.yml`) and `examples/agent-hooks/new-files-from-generators/`, the way Claude Code runs them. It needs git.
- `test/generator_library_test.rb` makes a small Rails app, copies `examples/agent-session/generator-library/` into it, runs the tests that ship with the generators, and generates, migrates and saves a model. It needs the rails and sqlite3 gems.

CI runs both. The example repo has the same hooks and generators: when you change one here, change it there.

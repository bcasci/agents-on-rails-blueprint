# Maintaining this repo

You are an AI agent, and a person has asked you to change this blueprint repo itself. This guide tells you how the repo is organized, how to write for it, how to prove a change, and what never to do. If you were instead asked to set up someone's Rails app with the blueprint, read [the applying guide](apply-the-blueprint.md).

## What this repo is for

The repo shows the shape of a Rails app that AI coding agents can manage: which checks run, where they run, and at which moment of a change. It is extracted from one person's Rails app, Boswell, and from the blog post [How I configure a Rails app to be managed by AI](https://www.brandoncasci.com/2026/12/16/how-i-configure-a-rails-app-to-be-managed-by-ai.html). It is not a complete toolkit. Readers finish the last part of the work in their own repo, and contributions are welcome.

It has two kinds of readers. People read the README and the chapters to understand the ideas. AI agents read [the applying guide](apply-the-blueprint.md) and [grid.yml](../../grid.yml) to learn how to change a Rails repo to work the same way. Every change must keep both readers in mind.

## How the repo is organized

| Part | What it is |
| --- | --- |
| [grid.yml](../../grid.yml) | The source of truth for every ID, name and path: the columns, steps, moments, chapters, concepts and boxes. When a chapter and grid.yml disagree, the chapter is wrong. |
| [docs/grid.svg](../grid.svg) | The diagram. Each box in grid.yml has a group in the SVG with the same ID and label. |
| The chapters, `docs/01-*.md` to `docs/10-*.md` | One file per chapter, at the `path` grid.yml gives it. Chapters 03 to 08 have one section per concept, in the layout [docs/CONVENTIONS.md](../CONVENTIONS.md) describes. |
| [docs/terms.md](../terms.md) | The meaning of each term, and the words the repo does not use. |
| [docs/CONVENTIONS.md](../CONVENTIONS.md) | The IDs, file paths, heading layout, example forms and writing style that every chapter and example follows. Read it before your first change. |
| [examples/](../../examples/) | Excerpts from Boswell, templates, configuration snippets and the four rules with example inputs, in `examples/<column id>/<concept id>/`. |
| [bin/check-blueprint](../../bin/check-blueprint) | The self-check, which keeps the documents consistent with grid.yml. Its tests are in `test/check_blueprint_test.rb`. |
| `test/checks_runner_test.rb` | Tests of the starter checks runner, the starter `config/harness.yml` it reads, and the starter git hooks, which are working code. |

## How to write

[docs/CONVENTIONS.md](../CONVENTIONS.md) has the full rules. The ones broken most often:

- Use plain words and full sentences that say who does what and when. Do not use jargon or compressed labels.
- Define a term the first time a chapter uses it, and add any new term to [docs/terms.md](../terms.md) in the same pull request.
- Be exact. Do not call something "final", "done" or "untouched" unless it literally is. Name the file you mean, and keep similar things apart: for example, `bin/ci` (the command) and `config/ci.rb` (the file it reads) are different files.
- Say "acceptance checklist" for the list of results a change must deliver. [docs/terms.md](../terms.md) lists the words to avoid.
- Name a moment by its plain name first, then its Claude Code event: "before a tool runs (Claude Code: PreToolUse)".
- Describe Boswell as an example ("Boswell does X"), never as the only way, and never say the blueprint solves every repo's problems.
- Keep it simple. Choose the form that explains a part best: prose, a short excerpt, a template or a snippet. Use a rule with example inputs (RULE.md and cases.yml) only for the four rules with exact behavior.

## How to prove a change

Run these from the repo root before you push. Each one must exit with status 0.

```bash
ruby bin/check-blueprint            # the self-check: grid.yml, diagram, chapters, terms, links, rule examples
ruby test/check_blueprint_test.rb   # needed when you change bin/check-blueprint
ruby test/checks_runner_test.rb     # needed when you change the starter checks runner, harness.yml or git hooks (needs the activesupport gem)
```

CI runs all three on every pull request, in `.github/workflows/check.yml`. When you change the self-check, add a test for the new rule. When you add a file, the self-check already covers it if it is a Markdown file (links and words to avoid) or a `cases.yml` under `examples/`.

## Pull requests

- Keep each pull request to one subject, and say in its description what you checked and how.
- A pull request merges only when CI passes. The repo owner decides who merges.
- Rebase on `main` right before merging. Several pull requests often change the README's reading list at the same time, and they conflict on those lines.
- If you rename an ID, rename it everywhere in the same pull request: grid.yml, the diagram, every chapter and every example folder.

## Versions

Each version is a git tag, such as `v0.1.0`, with a GitHub release and an entry in [CHANGELOG.md](../../CHANGELOG.md). Tag this repo and [agents-on-rails-example](https://github.com/bcasci/agents-on-rails-example) together, with the same version name. The example's README states which version of the blueprint it matches. When a change to the blueprint changes what the example would contain, update the example before both repos get the next tag.

## What never to do

- Never guess another coding tool's event names. For tools other than Claude Code, write "To be explored", and invite a contribution that cites that tool's documentation.
- Never copy a Boswell excerpt without removing names of customers, tenants, products and people, issue and pull request numbers, and internal dates. Keep each excerpt under 30 lines.
- Never let a chapter disagree with grid.yml. Change grid.yml first, then the chapters.
- Never add a step to the self-check that needs an AI model or a network call. It decides pass or fail with plain Ruby.
- Never claim that something was tested when it was not. Say what you ran and what you did not.

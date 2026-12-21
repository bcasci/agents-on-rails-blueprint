# Maintaining this repo

You are an AI agent, and a person has asked you to change this blueprint repo itself. This guide tells you how the repo is organized, how to write for it, how to prove a change, and what never to do. If you were instead asked to set up someone's Rails app with the blueprint, read [the applying guide](apply-the-blueprint.md).

## What this repo is for

The repo shows the shape of a Rails app that AI coding agents can manage: which checks run, where they run, and at which moment of a change. It is extracted from one person's Rails app, Boswell, and from the blog post [How I configure a Rails app to be managed by AI](https://www.brandoncasci.com/2026/12/16/how-i-configure-a-rails-app-to-be-managed-by-ai.html). It is not a complete toolkit. Readers finish the last part of the work in their own repo, and contributions are welcome.

It has two kinds of readers. People read the README and the chapters to understand the ideas. AI agents read [the applying guide](apply-the-blueprint.md) and [grid.yml](../../grid.yml) to learn how to change a Rails repo to work the same way. Every change must keep both readers in mind.

## How the repo is organized

| Part | What it is |
| --- | --- |
| [grid.yml](../../grid.yml) | The source of truth for every ID, name and path: the columns, steps, moments, chapters, concepts and boxes. When a chapter and grid.yml disagree, the chapter is wrong. |
| [deliverables.yml](../../deliverables.yml) | Everything the next release promises a reader, and the files that deliver each promise. Only the owner merges a change to it. |
| [docs/grid.svg](../grid.svg) | The diagram. Each box in grid.yml has a group in the SVG with the same ID and label. |
| The chapters, `docs/01-*.md` to `docs/10-*.md` | One file per chapter, at the `path` grid.yml gives it. Chapters 03 to 08 have one section per concept, in the layout [docs/CONVENTIONS.md](../CONVENTIONS.md) describes. |
| [docs/terms.md](../terms.md) | The meaning of each term, and the words the repo does not use. |
| [docs/CONVENTIONS.md](../CONVENTIONS.md) | The IDs, file paths, heading layout, example forms and writing style that every chapter and example follows. Read it before your first change. |
| [examples/](../../examples/) | Excerpts from Boswell, templates, configuration snippets and the four rules with example inputs, in `examples/<column id>/<concept id>/`. |
| [bin/check-blueprint](../../bin/check-blueprint) | The self-check, which keeps the documents consistent with grid.yml and confirms that the files in deliverables.yml exist. Its tests are in `test/check_blueprint_test.rb`. |
| `test/custom_linter_rules_test.rb` | Runs the tests of the example linter rules, and proves that RuboCop, StandardRB and Herb load them. |
| `test/check_exceptions_test.rb` | Tests of the starter check of approved exceptions, with RuboCop, StandardRB and Herb. |
| `test/acceptance_checklist_hook_test.rb`, `test/stop_hook_test.rb` | Tests of the two starter agent hooks, which are working code. They run every case of the hook's `cases.yml`. `test/agent_hook_test_case.rb` holds what they share. |
| `test/checks_runner_test.rb` | Tests of the starter checks runner, the starter `config/harness.yml` it reads, and the starter git hooks, which are working code. |
| `test/review_workflow_test.rb` | Tests of the starter review workflow: it runs the workflow's own steps against a stand-in for GitHub. |
| `test/merge_test.rb` | Tests of the starter merge script, with the same stand-in for GitHub. |
| `test/weekly_cleanup_test.rb` | Tests of the starter weekly job: its measuring script, the one issue it keeps, and its workflow file. |
| `test/check_limits_test.rb` | Tests of the starter limits check: every case of its `cases.yml`, and the script in a throwaway repo. |
| `test/agent_hooks_test.rb` | Tests of the starter agent hooks. |
| `test/generator_library_test.rb` | Uses the generator library in a throwaway Rails app, and runs the tests that ship with it. |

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
ruby bin/check-blueprint            # the self-check: grid.yml, diagram, chapters, terms, links, rule examples, deliverables
ruby test/check_blueprint_test.rb   # needed when you change bin/check-blueprint
ruby test/acceptance_checklist_hook_test.rb   # needed when you change that starter hook, its settings.json or its cases.yml
ruby test/stop_hook_test.rb                   # the same, for the stop hook
ruby test/checks_runner_test.rb     # needed when you change the starter checks runner, harness.yml or git hooks (needs the activesupport gem)
ruby test/custom_linter_rules_test.rb  # needed when you change the example linter rules (needs the rubocop and standard gems, and Node)
ruby test/check_exceptions_test.rb  # needed when you change check-exceptions, the example linter rules or harness.yml (the same gems, and Node)
ruby test/review_workflow_test.rb   # needed when you change review.yml, count-checklist or the pull request template (needs jq)
ruby test/merge_test.rb             # needed when you change the merge script or count-checklist (needs jq)
ruby test/weekly_cleanup_test.rb    # needed when you change the weekly cleanup script or its workflow (needs jq)
ruby test/check_limits_test.rb      # needed when you change check-limits or its cases.yml
ruby test/agent_hooks_test.rb       # needed when you change a starter agent hook
ruby test/generator_library_test.rb # needed when you change the generator library (needs the rails and sqlite3 gems)
```

CI runs all of them on every pull request, in `.github/workflows/check.yml`. When you change the self-check, add a test for the new rule. When you add a file, the self-check already covers it if it is a Markdown file (links and words to avoid) or a `cases.yml` under `examples/`.

### What has been proven, and how

Before version 0.2.0, an agent that did not build the examples tried each one. It wrote the expected results first.

- **Every example in the example repo,** by doing the thing its check should catch. The review status and the merge script ran on a real pull request.
- **The agent hooks, in the real Claude Code program,** started in a clone of the example repo. A small local server took the place of the AI model and sent scripted tool calls. So this proves that Claude Code loads the hooks and passes on their refusals. It does not show how a model reacts to one.
- **The stop hook, twice:** as it ships, and with its checklist check turned on.
- **The First stage, on a new Rails app,** by a fresh agent that had only this repo and the owner's answers. It wrote down each place where the guide was wrong or unclear.

Not proven: the steps that need a credential (the agent that reviews a pull request, and the one that opens cleanup pull requests), and every coding tool except Claude Code.

## The list of deliverables

[deliverables.yml](../../deliverables.yml) has one entry for each thing the next release promises a reader. An entry names the files that deliver the promise, the open issue that will, or both when part of it is there. The self-check fails when a file on the list is missing.

- **Change the list first.** When the scope of a release grows or shrinks, change the list before any file it affects. This includes a promise made in a conversation or in a plan.
- **Only the owner merges a change to the list,** so nobody drops a promise without the owner knowing. An agent may merge it when the owner has seen that change and said to merge it. No check enforces this rule. If your pull request finishes an issue on the list, leave the list alone and say so in the description. The release step below replaces the issue numbers with files.
- **Write the scenarios for a proof from the list,** one for each entry, not from the chapters. A chapter cannot show what was left out of it.
- **Do not rely on the self-check alone.** It sees that a file exists. It cannot see what the file says, or anything in agents-on-rails-example.

## Pull requests

- Keep each pull request to one subject, and say in its description what you checked and how.
- A pull request merges only when CI passes. The repo owner decides who merges.
- Add an entry under `## [Unreleased]` in [CHANGELOG.md](../../CHANGELOG.md) when a reader would notice the change.
- Rebase on `main` right before merging. Several pull requests often change the README's reading list at the same time, and they conflict on those lines.
- If you rename an ID, rename it everywhere in the same pull request: grid.yml, the diagram, every chapter and every example folder.

## Releasing a version

The file [VERSION](../../VERSION) holds the current version, such as `0.1.0`. On every push to `main`, the workflow `.github/workflows/release.yml` reads it. If that version has no git tag yet, the workflow creates the tag (`v0.1.0`) and the GitHub release. Never create a tag or a release by hand.

This repo and [agents-on-rails-example](https://github.com/bcasci/agents-on-rails-example) each release on their own. This repo goes first. The example follows once it matches the new version, and its release takes the same number. Neither workflow checks the other repo. Open the release pull request when every issue in the milestone named after the version, such as `v0.2.0`, is closed.

1. Finish the list. In a pull request that the owner merges, remove each issue number from [deliverables.yml](../../deliverables.yml) after you confirm that the issue is closed and its result is there, and list the files that deliver it. Then read the whole list back to the owner, each promise with where to find it, and wait for the owner to agree. The self-check fails the release pull request while an issue number is left.
2. Pick the number. While the version starts with 0, raise the middle number when a reader gets something new or must change something (`0.1.0` to `0.2.0`), and the last number when the release only has fixes (`0.1.0` to `0.1.1`).
3. Release this repo with a pull request that changes `VERSION` and, in [CHANGELOG.md](../../CHANGELOG.md), moves the entries under `## [Unreleased]` to a new heading such as `## [0.2.0] - 2027-01-15`. Those entries become the release notes, so use full web addresses for links there.
4. After the merge, read the result of the `release` workflow and confirm that the release exists.
5. Bring the example up to this version in its own repo, and follow "Releases" in its `AGENTS.md`.
6. Start the next list. When the next version's scope is agreed, set `version:` in deliverables.yml to that version and add its promises. Keep the entries of the last release, so the self-check still notices when one of their files disappears.

The workflow does nothing when the tag already exists. It creates no tag, and fails with the reason, unless all of these are true: `CHANGELOG.md` has entries for the version, the version's milestone has no open issues (a version without a milestone is fine), and the `check` workflow passed on that commit. That workflow runs the self-check, which includes the list of deliverables. After a failed run, fix what it reports. The next push to `main` tries again, or you can re-run the failed run.

## What never to do

- Never guess another coding tool's event names. For tools other than Claude Code, write "To be explored", and invite a contribution that cites that tool's documentation.
- Never copy a Boswell excerpt without removing names of customers, tenants, products and people, issue and pull request numbers, and internal dates. Keep each excerpt under 30 lines.
- Never let a chapter disagree with grid.yml. Change grid.yml first, then the chapters.
- Never add a step to the self-check that needs an AI model or a network call. It decides pass or fail with plain Ruby.
- Never claim that something was tested when it was not. Say what you ran and what you did not.

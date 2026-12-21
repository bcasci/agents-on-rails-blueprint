# Changelog

Each version of the blueprint is a git tag and a GitHub release in this repo. The example,
[agents-on-rails-example](https://github.com/bcasci/agents-on-rails-example), gets a tag with the same
name, built from that version of the blueprint. A pull request adds its entry under Unreleased.

## [Unreleased]

- Five working custom linter rules in [examples/git-hooks/checks-at-commit-and-push/custom-linter-rules/](https://github.com/bcasci/agents-on-rails-blueprint/tree/main/examples/git-hooks/checks-at-commit-and-push/custom-linter-rules), based on Boswell's. Version 0.1.0 described custom rules but had no working example. Three check Ruby, through RuboCop or StandardRB. Two check ERB templates, through Herb. Each has a test, a message that names the fix, and the document the message points to.
- Chapter 06 links the examples. Chapter 10 and the guide for AI agents now include a first custom rule in the First stage, so an agent that applies the blueprint proposes one.

## [0.1.0] - 2026-12-21

The first version.

- The grid: four columns (the agent session, agent hooks, git hooks, and CI and the pull request), the eight steps of one change, and a weekly job. It is drawn in `docs/grid.svg` and written as data in `grid.yml`.
- Ten chapters, from the principles to getting started, and a list of terms in `docs/terms.md`.
- Examples for each concept in `examples/`: short excerpts from Boswell, templates, starter files, and four rules with example inputs (RULE.md and cases.yml).
- One settings file, `config/harness.yml`, for the blueprint's own concepts: the checks, the limits, the approved exceptions, the rule files and the kinds of files that come from a generator. Only the owner merges a change to it. Tools keep their own settings files.
- One list of checks, the `checks` section of `config/harness.yml`, run by one small runner, `bin/checks`, at commit, at push and in CI. Rails' own `bin/ci` reads the same list through `config/ci.rb`.
- `AGENTS.md` for AI agents, with two guides: applying the blueprint to a Rails repo, and maintaining this repo.
- Proved by an AI agent (Claude Code) that applied the First stage to a new Rails 8.1 app. The result is [agents-on-rails-example v0.1.0](https://github.com/bcasci/agents-on-rails-example/releases/tag/v0.1.0). Other coding tools are marked "To be explored".

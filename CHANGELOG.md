# Changelog

Each version of the blueprint is a git tag and a GitHub release in this repo. The example,
[agents-on-rails-example](https://github.com/bcasci/agents-on-rails-example), gets a tag with the same
name, built from that version of the blueprint. A pull request adds its entry under Unreleased.

## [Unreleased]

- The README says that Boswell, where the blueprint comes from, is a product run by one person with AI agents, and links to how the rest of it is run.

## [0.2.0] - 2026-12-21

- Five working custom linter rules in [examples/git-hooks/checks-at-commit-and-push/custom-linter-rules/](https://github.com/bcasci/agents-on-rails-blueprint/tree/main/examples/git-hooks/checks-at-commit-and-push/custom-linter-rules), based on Boswell's. Version 0.1.0 described custom rules but had no working example. Three check Ruby, through RuboCop or StandardRB. Two check ERB templates, through Herb. Each has a test, a message that names the fix, and the document the message points to.
- Chapter 06 links the examples. Chapter 10 and the guide for AI agents now include a first custom rule in the First stage, so an agent that applies the blueprint proposes one.
- A working starter of the hook that refuses file edits until the acceptance checklist has a line, `pre-edit-acceptance-checklist.rb`, and a filled-in checklist that shows what a good one looks like.
- A working starter of the hook that sends the agent back while its work is unfinished, `stop-until-done.rb`. You write one method, `done?`; three real checks are in it as commented code.
- A starter check that fails a test when a page runs the same database query once per row of a list, in `examples/agent-session/agent-tests-own-work/`. The folder has the failure an agent sees.
- Two new templates in `examples/agent-session/instructions-first/`: an AGENTS.md for one folder, and a skill. Chapter 03 says where Claude Code looks for each, checked against its documentation.
- The review starter works without a credential: `review.yml` counts the acceptance checklist and posts the `review` status, which says that no agent reviewed the code. The reviewing agent stays in the file, commented out, with the steps to turn it on. Editing the description runs the count again. Pull requests from Dependabot pass without a checklist.
- A starter `pull_request_template.md` that holds the acceptance checklist.
- The two workflow files that post the statuses are now rule files, listed under `owner_files`, because GitHub runs the pull request's own copy of them.
- The merge starter has tests for each refusal, a clear refusal for an old commit and for a pull request that is not open, a marked place for your own conditions, and an answer for Dependabot. It is saved as `bin/merge`, and is now a rule file itself.
- The weekly cleanup starter runs as it ships: `bin/weekly-cleanup` lists slow tests, leaves out the approved exceptions, and keeps the list in one GitHub issue. The workflow no longer has blanks to fill in. The step where an agent opens a pull request stays in it, commented out. `weekly-cleanup.template.yml` is now `weekly-cleanup.yml`.
- A starter check for numbers that only improve, `check-limits`. It gives the expected answer for every case of `cases.yml` about a limit, and prints a note for the owner when a change loosens or removes one.
- One agent per task, the words in the Build box of the diagram, is now a concept with its own section in chapter 04. `examples/agent-session/one-agent-per-task/` has a starter agent definition and a template for the prompt the main agent gives it.
- Approved exceptions work for custom linter rules. A new starter, `check-exceptions`, fails when a comment turns off one of your rules and the `exceptions` section of `config/harness.yml` does not name that file and rule. An entry needs a reason. In version 0.1.0 nothing read that section. Its comment in the starter `harness.yml` now says which scripts read it.
- A working generator library in [examples/agent-session/generator-library/](https://github.com/bcasci/agents-on-rails-blueprint/tree/main/examples/agent-session/generator-library): a model and its test file. The files they make cite your rules and mark each decision the agent must still make. A citation of a rule that does not exist stops the generator before it writes a file, and a check fails while a mark remains.
- Two working agent hooks. One refuses a new file that a generator should make, from the `generators` section of `config/harness.yml`. The other refuses unsafe commands, with a marked place for your own refusals. Version 0.1.0 had only excerpts of Boswell's.
- Two list items in `grid.yml` load as one item each. A comma outside quotes had split each in two.
- A list of everything this version promises, [deliverables.yml](https://github.com/bcasci/agents-on-rails-blueprint/blob/main/deliverables.yml), with the files that deliver each promise. The self-check fails when one of those files is missing, and a version cannot be released while a promise on the list still waits for an issue. Version 0.1.0 shipped without things it had promised, and no check noticed.
- Chapter 10's build order now includes the acceptance checklist and the hook that does not let the agent stop until done in the First stage, and the check for repeated database queries, mutation testing and screen testing in the Later stage. Version 0.1.0 left the last three out and put the first two in the Next stage. The guide for AI agents gives the same order.
- Chapter 10 names four numbers that show whether the setup works, says where each comes from, and has the commands that read them from GitHub.
- Chapter 09 now follows a real change from Boswell, from its records, instead of an invented one. It shows two of Boswell's custom linter rules refusing the agent's work, and says what was removed, what was shortened and what is not recorded. The filled-in acceptance checklist in the examples comes from the same change.
- Chapter 06 says how a written rule can become a check: look for a ready-made linter rule first, such as `Rails/DefaultScope`, and write your own when none fits.
- Principle 2 in chapter 01 has an example of how Boswell applies it, like the other four.
- The starter hook that refuses unsafe commands also reads a git command after a word of the shell (`if ...; then`, a loop, `{`, `!`) and after `timeout`, or after `nice`, `sudo` or `env` with an option that takes a value. Before, `if true; then git commit -n; fi` got through. Its `cases.yml` has eight more cases.
- The same hook refuses `config/*.key`, `kamal secrets` and `.kamal/secrets`. Before, it knew a key file only by its full name, and nothing of Kamal, Rails' deploy tool.
- The starter `ci.yml` also runs on a push to `main`, as the workflow Rails generates does. Before, the commit that a merge creates had no `ci` status, although chapter 07 says to deploy only a commit whose checks passed.
- The guide for AI agents answers the questions a fresh agent had in the First stage: where to work, what goes in AGENTS.md first, where the tests of the hooks are, and what to do with the checklist when there is no pull request.
- The commit and push steps of the starter `harness.yml` check a changed agent hook too. The pattern `*.rb` does not match the hidden folder `.claude/`.
- Chapter 05 names the RuboCop setting that must come with an `Include` for the agent hooks. Without it, RuboCop checked only the hooks and none of the app.
- A short standards document that an app copies as `docs/standards/harness.md`. It says which parts of the harness to test and how, what not to test, and when to add a check.

## [0.1.0] - 2026-12-21

The first version.

- The grid: four columns (the agent session, agent hooks, git hooks, and CI and the pull request), the eight steps of one change, and a weekly job. It is drawn in `docs/grid.svg` and written as data in `grid.yml`.
- Ten chapters, from the principles to getting started, and a list of terms in `docs/terms.md`.
- Examples for each concept in `examples/`: short excerpts from Boswell, templates, starter files, and four rules with example inputs (RULE.md and cases.yml).
- One settings file, `config/harness.yml`, for the blueprint's own concepts: the checks, the limits, the approved exceptions, the rule files and the kinds of files that come from a generator. Only the owner merges a change to it. Tools keep their own settings files.
- One list of checks, the `checks` section of `config/harness.yml`, run by one small runner, `bin/checks`, at commit, at push and in CI. Rails' own `bin/ci` reads the same list through `config/ci.rb`.
- `AGENTS.md` for AI agents, with two guides: applying the blueprint to a Rails repo, and maintaining this repo.
- Proved by an AI agent (Claude Code) that applied the First stage to a new Rails 8.1 app. The result is [agents-on-rails-example v0.1.0](https://github.com/bcasci/agents-on-rails-example/releases/tag/v0.1.0). Other coding tools are marked "To be explored".

# Terms

These are the words the blueprint uses, with the meaning it gives them. Every chapter uses them in this sense. When a chapter needs a new term, add it here in the same pull request.

## Terms used in this repo

- **Grid**: the blueprint's diagram ([02 · The grid](02-the-grid.md)). Its columns are the places where checks run, and its rows are the steps of one change.
- **Column**: one place where checks run: the agent session, agent hooks, git hooks, or CI and the pull request.
- **Step**: one row of the grid, such as "5 · Commit". The eight steps run from receiving the task to merging it.
- **Box**: one cell of the grid, where a column meets a step. It says what happens there.
- **Concept**: one idea of the blueprint, placed in a box, such as "the agent cannot stop until done". Chapters 03 to 08 give each concept the same sections, including what to keep as is, what to set for your repo and where to add your own.
- **Issue**: a written task in the repo's tracker, such as a GitHub issue, that says what a change must deliver.
- **Setup script**: the script a person runs once after cloning the repo, `bin/setup` in Rails.
- **Agent**: an AI model working inside a coding tool, such as Claude Code, that reads, edits and runs code in a repo.
- **Main agent**: the agent a person gave the change to. In a large change it starts a separate agent for each task, and owns everything around them: the acceptance checklist, the review, the push and the pull request.
- **Coding tool**: the program the agent works in, such as Claude Code. Other tools include Codex, Cursor and Gemini CLI.
- **Hook**: a small script that a tool runs automatically at a set moment. Agent hooks run inside the coding tool, for example before the agent edits a file. Git hooks run when git commits or pushes.
- **Moment**: a point in the life of a change at which a check can run, such as "before a tool runs" or "at commit". The blueprint gives each moment a plain name, and names the matching Claude Code event beside it.
- **Claude Code event**: the name Claude Code gives a moment at which it runs hooks, such as SessionStart, PreToolUse or Stop.
- **Check**: any automated test of the work, such as a hook, a linter, a test suite or a review. A check that fails stops the work, unless the repo marks it as advice only, which prints findings without stopping anything.
- **Refusal**: what a check does when it stops the agent. The refusal message says what is wrong and what to do instead.
- **Linter**: a program that checks code for style and known patterns. RuboCop is the usual linter for Ruby.
- **Custom linter rule**: a linter rule a team writes for its own conventions, such as "every controller action checks permissions".
- **Cop**: RuboCop's word for one linter rule. StandardRB runs on RuboCop, so its rules are cops too.
- **Herb**: a linter for ERB templates, the files that mix HTML and Ruby in a Rails app.
- **Acceptance checklist**: the list of results a change must deliver, one per line. The agent writes it before editing any code. When a result is delivered, the agent ticks its line and adds proof, such as the name of the test that shows it. Checks confirm that every line is ticked with proof before the work can finish or merge.
- **Proof**: the evidence beside a ticked line of the acceptance checklist, such as the name of a test or the output of a command.
- **Pull request**: a request to merge one branch into another, usually main. On GitHub it is where checks post their results and where the review happens.
- **CI (continuous integration)**: the service that runs the checks on every push to a pull request, for example GitHub Actions.
- **Workflow**: a file in the repo that tells the CI service which jobs to run and when, such as a file under `.github/workflows/` for GitHub Actions.
- **Base branch**: the branch a pull request will merge into, usually main. The review reads its rules from the base branch, so a pull request cannot change its own review.
- **Pull request template**: a file whose text GitHub puts in the description of each new pull request. In this blueprint it holds the acceptance checklist.
- **Status**: the pass or fail mark that CI posts on a pull request. The blueprint uses two, called "both statuses": one for the automated checks and one for the review by a second agent.
- **Reviewing agent**: a second AI agent, started by CI, that judges the change against its requirements and against REVIEW.md. It does not write the change.
- **REVIEW.md**: the file that tells the reviewing agent what counts as a problem that blocks a merge.
- **Generator**: a command that creates a new file from a template, such as `bin/rails generate`.
- **Citation**: a pointer to one rule, written as the path of its standards document, `#`, and the rule's ID, such as `docs/standards/models.md#scopes`. The ID is an anchor on the line above the rule: `<a name="scopes"></a>`.
- **Standards document**: a short document about one topic, such as testing or naming, that says how the repo does it. The root instruction file points to an index of them.
- **Standards index**: one short list of the standards documents, with one line each saying when to read it. The root instruction file points to it.
- **Root instruction file**: the instruction file at the top of the repo, such as AGENTS.md, that the agent reads when its session starts. For Claude Code, make CLAUDE.md a link to AGENTS.md.
- **Skill**: a saved set of instructions for a task the agent repeats, which the coding tool loads when the task comes up.
- **Blocker**: a problem only a person can solve, which the agent records and reports. A recorded blocker lets the agent stop before the work is finished.
- **Owner**: the person responsible for the repo. Some decisions belong only to the owner, including changes to the rule files.
- **Rule files**: the files an agent could change to loosen its own rules: the instruction files (AGENTS.md and similar), REVIEW.md, the harness file, the two workflow files that post the statuses, the merge script, the agent hooks with the coding tool's settings file, and the git hooks. Only the owner merges changes to them. Standards documents and linter settings go through the normal review.
- **Harness file**: `config/harness.yml`, the one file of settings that the blueprint's own checks read. Its sections are the list of checks, the limits, the approved exceptions, the rule files, and the kinds of files that come from a generator. A tool that has its own settings file, such as RuboCop with `.rubocop.yml`, keeps it. The harness file is a rule file.
- **Limit**: a number the checks enforce, such as lines of test per line of code. It may move only in the better direction: a maximum can be lowered but never raised, and a minimum, such as test coverage, can be raised but never lowered.
- **Recorded existing problems**: a list of problems that were in the code before a check was added. The check ignores them, so only new problems fail.
- **Scheduled job**: a CI job that runs on a timer, such as every Monday morning, instead of on a push.
- **System test**: a Rails test that drives a browser through the app's pages. It is the slowest kind of test.
- **Flaky test**: a test that fails and passes on the same code, so its failures cannot be trusted.
- **Dead code**: code that nothing calls any more. Tools that look for it can only guess in Rails, because Rails often calls methods by names built while the app runs.
- **Mutation testing**: a way to test the tests. A tool makes one small deliberate bug at a time and runs the tests; a bug that no test catches points at a missing test.
- **Exception (to a finding)**: a finding kept on purpose, such as one file that breaks one custom linter rule. The owner approves it as an entry in the `exceptions` section of the harness file, with a reason and an end date. After the date, the finding counts again.

## Words we do not use

Use the word on the right instead. The repo's self-check fails when a word on the left appears outside a code block or inline code.

- "done list": say "acceptance checklist".
- "done criteria": say "acceptance checklist".
- "gate": say "check".
- "guardrail": say "check".

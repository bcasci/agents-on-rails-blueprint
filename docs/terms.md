# Terms

These are the words the blueprint uses, with the meaning it gives them. Every chapter uses them in this sense. When a chapter needs a new term, add it here in the same pull request.

## Terms used in this repo

- **Agent**: an AI model working inside a coding tool, such as Claude Code, that reads, edits and runs code in a repo.
- **Coding tool**: the program the agent works in, such as Claude Code. Other tools include Codex, Cursor and Gemini CLI.
- **Hook**: a small script that a tool runs automatically at a set moment. Agent hooks run inside the coding tool, for example before the agent edits a file. Git hooks run when git commits or pushes.
- **Moment**: a point in the life of a change at which a check can run, such as "before a tool runs" or "at commit". The blueprint gives each moment a plain name, and names the matching Claude Code event beside it.
- **Claude Code event**: the name Claude Code gives a moment at which it runs hooks, such as SessionStart, PreToolUse or Stop.
- **Check**: any automated test of the work, such as a hook, a linter, a test suite or a review. A check either passes or stops the work.
- **Refusal**: what a check does when it stops the agent. The refusal message says what is wrong and what to do instead.
- **Linter**: a program that checks code for style and known patterns. RuboCop is the usual linter for Ruby.
- **Custom linter rule**: a linter rule a team writes for its own conventions, such as "every controller action checks permissions".
- **Acceptance checklist**: the list of results a change must deliver, one per line. The agent writes it before editing any code. When a result is delivered, the agent ticks its line and adds proof, such as the name of the test that shows it. Checks confirm that every line is ticked with proof before the work can finish or merge.
- **Proof**: the evidence beside a ticked line of the acceptance checklist, such as the name of a test or the output of a command.
- **Pull request**: a request to merge a branch into the main branch. On GitHub it is where checks post their results and where the review happens.
- **CI (continuous integration)**: the service that runs the checks on every push to a pull request, for example GitHub Actions.
- **Workflow**: a file in the repo that tells the CI service which jobs to run and when, such as a file under `.github/workflows/` for GitHub Actions.
- **Base branch**: the branch a pull request will merge into, usually main. The review reads its rules from the base branch, so a pull request cannot change its own review.
- **Status**: the pass or fail mark that CI posts on a pull request. Boswell uses two: one for the automated checks and one for the review.
- **Reviewing agent**: a second AI agent, started by CI, that judges the change against its requirements and against REVIEW.md. It does not write the change.
- **REVIEW.md**: the file that tells the reviewing agent what counts as a problem that blocks a merge.
- **Generator**: a command that creates a new file from a template, such as `bin/rails generate`.
- **Standards document**: a short document about one topic, such as testing or naming, that says how the repo does it. AGENTS.md points to each one.
- **Standards index**: one short list of the standards documents, with one line each saying when to read it. The root instruction file points to it.
- **Root instruction file**: the instruction file at the top of the repo, such as AGENTS.md, that the agent reads when its session starts. Claude Code reads CLAUDE.md, which can be a link to AGENTS.md.
- **Skill**: a saved set of instructions for a task the agent repeats, which the coding tool loads when the task comes up.
- **Blocker**: a problem only a person can solve, which the agent records and reports. A recorded blocker lets the agent stop before the work is finished.
- **Owner**: the person responsible for the repo. Some decisions belong only to the owner, including changes to the rule files.
- **Rule files**: the files that set the rules for the agent: the instruction files (AGENTS.md and similar), REVIEW.md, the limits, and the list of approved exceptions to linter rules. Only the owner merges changes to them.
- **Limit**: a number the checks enforce, such as lines of test per line of code. It can be lowered but never raised.
- **Recorded existing problems**: a list of problems that were in the code before a check was added. The check ignores them, so only new problems fail.
- **Scheduled job**: a CI job that runs on a timer, such as every Monday morning, instead of on a push.
- **Flaky test**: a test that fails and passes on the same code, so its failures cannot be trusted.
- **Dead code**: code that nothing calls any more. Tools that look for it can only guess in Rails, because Rails often calls methods by names built while the app runs.
- **Mutation testing**: a way to test the tests. A tool makes one small deliberate bug at a time and runs the tests; a bug that no test catches points at a missing test.
- **Exception (to a finding)**: a finding kept on purpose, recorded with a reason and an end date. After the date, the finding counts again.

## Words we do not use

Use the word on the right instead. The repo's self-check fails when a word on the left appears outside a code block or inline code.

- "done list": say "acceptance checklist".
- "done criteria": say "acceptance checklist".
- "gate": say "check".
- "guardrail": say "check".

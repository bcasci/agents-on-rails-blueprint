<!--
AGENTS.md: a template for the root instruction file. Every agent reads it when its session starts.
Keep it short enough to read in a minute. A rule for one topic goes in that topic's standards
document; a rule the agent keeps missing becomes a check.
Fill each [FILL: ...] and delete this comment.
AGENTS.md is a rule file: only the owner merges a change to it.
-->

# [FILL: app name]

[FILL: one or two sentences: what the app does and who uses it.]

Stack: [FILL: Rails version, database, front end, and the main gems an agent will meet, such as the authorization library and the job queue].

```bash
[FILL: command]   # start or reload the app
[FILL: command]   # the CI run: every check, the command CI runs (for example bin/ci). Run it to repeat a CI failure
[FILL: command]   # run the tests; say how to read the result, such as "pass or fail is the exit code"
[FILL: command]   # fix style automatically
[FILL: command]   # set up the database
```

## Every change

- Before you design or write code, read `docs/standards/INDEX.md` and open each standard the change touches.
- Write the acceptance checklist before you edit code. Tick each line only with proof.
- Build it the Rails way. A design that needs a workaround of the framework is wrong; change the design.
- Create each new file of the kinds in [FILL: the generator list, such as the generators section of config/harness.yml] with its generator.
- [FILL: a rule that applies to every change in this repo, in one sentence]
- [FILL: the rule for data that must never leak, such as "every query on customer data is limited to the current account"]

## Merging

- A pull request merges only when [FILL: each required status, by name: `ci` alone at first, `ci` and `review` once the review runs in CI] passes on its latest commit.
- A change to [FILL: the rule files: this file, REVIEW.md, config/harness.yml, the agent hooks with their settings, the git hooks] merges only by the owner.
- A merge never deploys. [FILL: the deploy command and who runs it.]

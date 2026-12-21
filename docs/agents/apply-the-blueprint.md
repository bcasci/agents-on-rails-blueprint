# Applying this blueprint to a Rails repo

You are an AI agent, and a person has asked you to set up their Rails repo with this blueprint. This guide tells you how. People start with [README.md](../../README.md) instead.

The blueprint describes a design, not a package. You will build each part in the person's repo, in the language and with the tools that repo already uses. Boswell, the app the blueprint comes from, is an example only. Do not copy its file names or tools unless they fit.

## The steps

1. **Read the grid.** Read [docs/02-the-grid.md](../02-the-grid.md) and [grid.yml](../../grid.yml). grid.yml lists every box of the diagram, the moment it acts at, and the concepts it holds. Each concept has three parts: what to keep as is, what to set for the repo, and where the repo can add its own checks.
2. **Look at the target repo.** List its agent hooks, git hooks, CI workflows, linters and tests, and what each one checks. Read its instruction files (AGENTS.md, CLAUDE.md or similar) if it has any.
3. **Compare, one concept at a time.** For each concept in grid.yml, note one of three answers: already present, missing, or present with a different tool. Name the file that shows it.
4. **Propose a plan before changing anything.** Show the person the comparison and the order you suggest. Start with the concepts in the "First" stage of [the getting-started chapter](../10-getting-started.md#the-order-to-build-in). Wait for the person's agreement. That chapter has three stages, in this order:
   - **First:** the root instruction file and the standards index, one command that runs every check, the git hooks at commit and push, the hook that refuses unsafe commands, the first custom linter rule, the acceptance checklist before any edit, and the hook that does not let the agent stop until done.
   - **Next:** the agent tests its own work with a REVIEW.md, the review by a second agent, and the merge rules.
   - **Later**, each only when the repo shows the need: more custom linter rules, new files from generators, the check for repeated database queries, mutation testing, screen testing by an agent, numbers that only improve, and the weekly cleanup.
5. **Build each chosen part from its chapter.** Each concept has one section in one chapter, named in grid.yml under `chapter`. Four concepts are rules with exact behavior; their `rule_with_examples` folder holds a description and a list of example inputs with expected results. Three of them also have a working starter in Ruby: `pre-bash-guard.rb`, `pre-edit-acceptance-checklist.rb` and `stop-until-done.rb`. Copy a starter to `.claude/hooks/`, keep it executable, and set the parts it marks. Otherwise build the rule in the repo's own language. Either way, keep working until every example gives the expected result.
   - The starter `stop-until-done.rb` holds nobody until its `done?` method checks something. Ask the person what "done" means in their repo, then uncomment or write those checks. If they have not decided, leave the stub and say in your report that the hook does not send the agent back yet.
   - Say in the repo's AGENTS.md where the acceptance checklist is stored, so the agent writes it before its first edit instead of after a refusal.
   - When you build the git hooks, also propose the first custom linter rules. Ask the person which mistakes they want refused, or suggest some that the repo's standards already name. The [example rules](../../examples/git-hooks/checks-at-commit-and-push/custom-linter-rules/) show the code, the test, the message and the settings that load them. Copy only the ones that fit the repo. With the first rule, add the starter [check-exceptions](../../examples/git-hooks/checks-at-commit-and-push/check-exceptions) as a `ci` step, so that a comment cannot turn the rule off without the owner's approval. If old comments already turn one of the rules off, list them for the owner; do not write the entries as if they were approved.
   - When you build "New files come from generators", start from the [generator library](../../examples/agent-session/generator-library/) and the [hook](../../examples/agent-hooks/new-files-from-generators/). First give the rules in the repo's own standards documents their IDs, then point the generators at them. Ask the person which kinds of files the agent gets wrong, and make generators for those only.
6. **Fill in the templates** with the repo's own stack, commands and rules. The templates for the instruction files are in [examples/agent-session/instructions-first/](../../examples/agent-session/instructions-first/). Add a sub-folder's AGENTS.md or a skill only for a folder or a repeated task the repo really has, and check that every command and file it names exists. A template marks each blank you must fill. Leave no blank unfilled. Three cases have no answer from the repo:
   - A line or step for a part you are not building now, such as a later stage, or a linter the repo does not use: leave it out, and note it in your plan.
   - A blank the repo cannot answer yet, such as the deploy command of an app with none: write that plainly ("No deploy is set up yet.") and list it for the person.
   - A file the template says is generated, such as the standards index, with no generator yet: write it by hand and say so in the file.
7. **Prove that each check acts.** For each check you add, make it fail once on purpose and show the person the refusal message. Then make it pass. Some parts need another kind of proof:
   - A part that refuses nothing, such as the session-start hook that turns the git hooks on: show its effect from a state where it is missing. For the git hooks, clone the repo fresh (the setting starts unset there), run the hook's command in the clone, and show the setting is on. Do not unset it in the working repo: the guard refuses that command, as it should.
   - The push hook: make a commit that skipped the commit hook without a skip option, for example with `git commit-tree`, then push it.
   - An agent hook: pipe the JSON the coding tool sends into the script, and show its exit code and message.
   - The review status: on a real pull request, leave one line of the acceptance checklist unticked and show that `review` fails, then tick it and show that it passes. Merge `count-checklist` to the main branch first, in its own pull request, because the workflow reads it from there.
   - The merge script: run it on a real pull request while a status is pending or failed, and on one that changes a rule file, and show both refusals. Then let it merge a pull request that passes. It reads `owner_files` from the main branch, so the owner merges that list first.
   - CI on GitHub: if the repo has no GitHub remote yet, prove the one command locally, and tell the person that the status itself is still unproven.
   - A whole run that stays red because a finding is left for the person (see the rules below): prove each other step passes on its own, with `bin/checks ci <step name>`, and list the steps that still fail and why.

## Rules for your work

- Keep any tool the repo already uses for a concept. Add the new check beside it. Replace nothing without the person's agreement.
- Moving a check that the CI workflow or Rails' `config/ci.rb` runs into the one command for every check ([chapter 07](../07-ci-and-pull-request.md#one-command-runs-every-check)) keeps that check; it is not a replacement. Keep every check they ran, such as Rails' setup, gem audit and seeds steps, or tell the person which one you drop and why. Keep the workflow's machine setup, such as installing libvips; that is not a check.
- If a check already fails before you change anything, such as a security advisory on a gem or on the Ruby version, resolve it when a fixed version exists. The tool's message usually names it, for example "upgrade to 2.0.3 or later". Upgrade the gem in the `Gemfile`, or the Ruby version in `.ruby-version` and every other file that names it (such as the `Dockerfile`), then run every check again and report the upgrade. Read the gem's changelog first: a new major version can change what the app must add, for example a gem it no longer installs. If no fixed version exists, stop and ask the person what to do. Never silence a finding yourself: do not add it to the tool's list of ignored findings (for Brakeman, `config/brakeman.ignore`; for bundler-audit, `config/bundler-audit.yml`) and do not switch off the step. Only the person decides that. A check that cannot run yet, such as system tests in an app with no `test/system/` folder, is left out with a comment that says when to add it back, and reported.
- Claude Code runs the agent hooks you add only after the person trusts the repo's folder. When you finish, tell the person to open the repo in Claude Code once and accept the trust prompt.
- Every refusal message you write says what is wrong and what to do instead, in one or two sentences.
- Use the repo's coding tool for agent hooks. grid.yml names the Claude Code event for each moment (`claude_code_event`). For another coding tool, find its matching event in that tool's own documentation. If it has none, run the same check in a git hook instead, and say so in your plan.
- The rule files belong to the person who owns the repo: the instruction files, REVIEW.md, `config/harness.yml` (the checks, the limits and the approved exceptions), the two workflow files that post the statuses, the merge script, and the agent hooks (with the coding tool's settings file) and git hooks you add. Put the settings of the blueprint's concepts in `config/harness.yml`, one section per concept, and leave each tool's own settings file where the tool expects it. Propose changes to them; do not merge them yourself.
- When a step needs a credential, such as the agent that reviews pull requests, never ask the person to paste it to you. Leave the step in the file commented out, say in the comment what it needs, and list the steps the person takes to turn it on. A status must then say what was not checked.
- Tell the agents of the repo, in its AGENTS.md, to fill in `.github/pull_request_template.md` when they open a pull request with a command. GitHub adds the template only on its website.
- Do not add a check that can be skipped by the agent. A hook that refuses commands that skip git hooks is one of the first parts to build. It stops a skip through a shell command. An agent could still edit a hook file itself; the merge rules of the Next stage stop that, because the hooks are rule files. Say so in your plan.

## Where each part is

| You need | Look in |
| --- | --- |
| The list of concepts, boxes and moments | [grid.yml](../../grid.yml) |
| What each word means | [docs/terms.md](../terms.md) |
| Why each part exists | [docs/01-principles.md](../01-principles.md) |
| How to read the grid | [docs/02-the-grid.md](../02-the-grid.md) |
| One change followed through every column | [docs/09-one-change.md](../09-one-change.md) |
| The order to build in, and the owner's role | [docs/10-getting-started.md](../10-getting-started.md) |
| The chapter for a concept | the `chapter` of the concept in grid.yml, then the `path` of that chapter |
| Rules with example inputs | the `rule_with_examples` folder of the concept in grid.yml |

If grid.yml marks a chapter `status: planned`, it is not written yet. For its concepts, use the `keep_as_is`, `set_for_your_repo` and `add_your_own` lines in grid.yml, and tell the person that the chapter is still to come.

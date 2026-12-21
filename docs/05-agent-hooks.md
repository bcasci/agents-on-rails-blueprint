# 05 · Agent hooks

This chapter covers the second column of the grid: agent hooks. An agent hook is a small script that the coding tool runs automatically at a set moment, before the agent's next action happens. The hook reads what the agent is about to do and either lets it through or refuses it with a message that says what to do instead.

Agent hooks act at three moments: when the session starts (Claude Code: SessionStart), before a tool runs (Claude Code: PreToolUse), and when the agent tries to finish (Claude Code: Stop). A "tool" here is any action the coding tool offers the agent, such as running a shell command, writing a file or editing one.

This chapter has three concepts:

- **Refusing unsafe commands**: before a shell command runs, a hook refuses commands that skip the git hooks or read secret files.
- **New files come from generators**: before a file is written, a hook refuses a hand-written new file of chosen kinds and names the generator to run.
- **The agent cannot stop until done**: when the agent tries to finish, a hook checks git, the acceptance checklist, the pull request and its statuses, and sends the agent back to work while anything is unfinished.

Two other hooks sit in the same column but belong to other chapters. The hook at "session starts" points git at the repo's own git hooks; [chapter 06](06-git-hooks.md#checks-at-commit-and-push) describes it. The hook that refuses file edits until the acceptance checklist has a line acts before a tool runs; [chapter 04](04-the-agents-work.md#acceptance-checklist-before-any-edit) describes it.

## How an agent hook works

Every concept in this chapter uses the same mechanism, so it is worth seeing once.

1. The repo registers each hook in the coding tool's settings file, with the moment it runs at and, for "before a tool runs", the tools it applies to. In Claude Code, that file is `.claude/settings.json`, and the tools are chosen with a pattern such as `Bash` or `Write|Edit`.
2. At that moment, the coding tool starts the hook script and passes it a description of the action as JSON on its standard input: the tool's name and its input, such as the shell command or the path of the file.
3. The script decides. If it exits normally and prints nothing, the action goes ahead. If it refuses, it prints its reason, and the coding tool shows that reason to the agent instead of running the action. In Claude Code, a script refuses by exiting with code 2 and writing the reason to its error output, or by printing a small JSON answer (examples in each folder below).
4. The agent reads the reason and acts on it. That is why every refusal names the fix.

A hook script is ordinary code. Boswell writes most of its hooks in Ruby because the app is in Ruby; any language the machine can run works. Each hook has its own test, which feeds it example inputs and checks its answer. Hooks live in a hidden folder (`.claude/hooks/`), and many linters skip hidden folders when they check the whole repo, StandardRB and RuboCop included. Make CI check that folder too, so it checks a hook the same way the commit hook does (the commit hook's file patterns must name the folder too, because `*.rb` does not match a hidden folder): add the folder to the linter's list of files where the linter has one (RuboCop's `Include`, together with the setting `inherit_mode: { merge: [Include, Exclude] }`; without it, your entry replaces RuboCop's own list, and RuboCop checks nothing but the hooks), or add a step that names the folder, such as `bin/standardrb .claude/hooks` (StandardRB has no such list). Put the test where the repo's one command for every check (chapter [07](07-ci-and-pull-request.md#one-command-runs-every-check)) runs it, such as `test/hooks/` in a Rails app, so a change that breaks a hook fails CI. The example repo has such tests in [test/hooks/](https://github.com/bcasci/agents-on-rails-example/tree/main/test/hooks). RuboCop's Rails style also skips every file in `bin/`, so it does not check a script such as `bin/checks`.

Two things decide whether a hook acts at all:

- **A hook that crashes does not refuse.** In Claude Code, only exit code 2 (or the JSON answer) refuses. Any other failure, such as an error in the script, is reported and the action goes ahead. So a hook must refuse when it cannot decide: catch its own errors, and refuse when it cannot read its input. A script cannot catch every error itself (a syntax error stops it before its first line runs), so the example settings run each hook before a tool as `<hook> || exit 2`: any failure of the script becomes a refusal. The hook at "tries to finish" is the exception. A refusal there sends the agent back to work, so a crashed hook that refused would never let the agent stop. That hook allows the stop when it cannot read its input, as Boswell's does, its own repeat limit ends any other loop, and its settings have no `|| exit 2`; the checks on the pull request still stand between unfinished work and the merge. Run its test on the Ruby (or other) version the repo uses, because a feature from a newer version makes the hook crash on an older one.
- **Claude Code runs a repo's hooks only in a folder the person has trusted.** The first time Claude Code opens a folder, it asks the person whether to trust it. Until they say yes, the hooks in `.claude/settings.json` do not run. After you add hooks, tell the person to open the repo in Claude Code once and accept that prompt.

Other coding tools have their own names for these moments, or none. Those columns are still to be explored; see the table in [the grid chapter](02-the-grid.md#other-coding-tools). A tool with no matching moment can still run the same checks in a git hook or in CI, later and more slowly.

## Refusing unsafe commands
<!-- concept: refuse-unsafe-commands -->

**When it acts:** Before a tool runs · Claude Code: PreToolUse, for the shell command tool (`Bash`).

Before the agent runs a shell command, a hook reads the command. If the command would skip the git hooks or read a secret file, the hook refuses it and says what to do instead. Every other command runs as usual.

### The mistake it prevents

The other checks only work if the agent cannot turn them off. Git lets anyone skip the commit and push hooks with one option (`git commit --no-verify`, or `-n`), or by pointing git at another hooks folder. An agent whose commit is refused by a linter can reach for that option to get past it, and the work then arrives in CI with the problems the commit hook was there to catch. Boswell's owner decided that agents may never skip the git hooks, and this hook makes the decision stick.

Secrets are the second risk. A Rails app keeps its keys in encrypted credentials, and one command can print them. An agent debugging a failing API call may try exactly that, and the secret then sits in the session's history.

### Keep as is

- A hook runs before every shell command and decides from the command's text alone, with no AI model.
- It refuses any command that skips the git hooks: the "no verify" option of any git command, `git commit -n`, and any change of git's hooks folder setting (`core.hooksPath`) to anything other than the repo's own hooks folder.
- It refuses any command that reads, decrypts or edits secret files.
- Reading a setting is allowed, and so is a commit message that mentions a flag, such as "use -n for a dry run". The hook reads the command the way the shell does: a quoted word is still an option (`git -c 'core.hooksPath=/dev/null'` skips the hooks), and only the value of an option such as `-m` is plain text. A script passed to `bash -c`, or a heredoc fed to a shell, is still checked, because it runs.
- The refusal names what was refused, why, and what to do instead: fix what the git hook reports, or ask the owner to change the secret.

The exact rule, with example commands and the expected answer for each, is in [examples/agent-hooks/refuse-unsafe-commands/](../examples/agent-hooks/refuse-unsafe-commands/). The folder also has a working hook in Ruby to copy, or build your own in your repo's language. Either way, run every example through it.

### Set for your repo

- **Which commands are refused.** Start with the git hook skips above; they apply to every repo that uses git hooks. Add commands only when an agent has actually done harm with them, since each refusal is one more thing the agent must work around.
- **Which files are refused.** List your secret files: for Rails, `config/master.key`, `config/credentials/*.key`, the `RAILS_MASTER_KEY` variable, and the `credentials:show` and `credentials:edit` commands; add `.env` files if you use them. Decide whether the encrypted credentials file may be committed by git (Boswell allows that one git command, since the file holds only encrypted text).
- **The message shown.** Write one or two sentences: what was refused and what to do instead. Name the person or command that handles the secret, so the agent does not try another way.

### Add your own

- **Refusals for risks specific to your repo.** Examples: a command that drops or resets the production database, a deploy command, a force push to the main branch. Add each one to the same hook, with its own example inputs, so the rule stays in one place. In the starter hook, the method `own_refusal` is the place for them.
- **The coding tool's own deny list.** Claude Code's settings can refuse reading or editing chosen files outright (`permissions.deny`). Boswell uses it for the secret files, and the hook covers the shell, where a file can be read by a command the deny list does not see. Use both.

### In Boswell

```ruby
# .claude/hooks/pre-bash-guard.rb (excerpt; the long patterns are shortened)
SECRET = %r{credentials:(?:edit|show|diff) | edit-credentials | \.credentials\b
            | RAILS_MASTER_KEY | master\.key | config/credentials/[^\s'"]*\.key}x

command = JSON.parse($stdin.read).dig("tool_input", "command").to_s

if (matched = command[SECRET])
  warn "credentials-guard: agents may not read, decrypt or edit the Rails credentials. " \
       "The product owner edits them with bin/edit-credentials. Matched: #{matched}"
  exit 2
end

matched = skip(command) # --no-verify, commit -n, a change of core.hooksPath; quoted text blanked first (see below)
exit 0 unless matched

reason = "hook-skip-guard: agents may not skip the git hooks. Fix what the hook reports and run the " \
         "command without the skip. Matched: #{matched.strip}"
puts JSON.generate({ hookSpecificOutput: { hookEventName: "PreToolUse", permissionDecision: "deny",
                                           permissionDecisionReason: reason } })
```

Notice that the secret check looks at the whole command, quoted text included, because a secret is often read through a quoted Ruby snippet such as `bin/rails runner '...'`. Boswell's skip check blanks all quoted text first, so a commit message can mention a flag. That goes too far: a quoted `-c 'core.hooksPath=/dev/null'` is blanked too, and slips through. The rule in the folder below fixes it by reading quotes the way the shell does. The two checks show the two ways Claude Code accepts a refusal: exit code 2 with a message, or a JSON answer. The folder [examples/agent-hooks/refuse-unsafe-commands/](../examples/agent-hooks/refuse-unsafe-commands/) has the rule, its examples, a working hook, a longer excerpt of Boswell's and the settings entry.

## New files come from generators
<!-- concept: new-files-from-generators -->

**When it acts:** Before a tool runs · Claude Code: PreToolUse, for the tools that write files (`Write`, `Edit`, `MultiEdit`).

For chosen kinds of files, a new file must come from a generator, a command that creates the file from a template, such as `bin/rails generate`. Before the agent writes a file, a hook checks whether the file is new and whether its path matches one of those kinds. If both are true, the hook refuses the write and names the generator to run. Editing a file that already exists is always allowed.

### The mistake it prevents

Some files in a Rails app must follow a pattern with several parts. In Boswell, a new tool class for the app's built-in AI assistant needs its base class, its translations in every language and a test. The instructions said to use the generator. Agents kept writing these files by hand, and each time one part was missing. The instruction was there; the agent skipped it. A refusal at the moment of writing turned a rule the agent forgot into a step it cannot skip.

A generator fixes the parts that never change, but some decisions still belong to the agent: which cases a test needs, which fixture to use. If the template simply fills those with defaults, the agent leaves the defaults in place. So the generated file marks each such decision, and a check fails while any mark remains.

### Keep as is

- A list names each kind of file: its name, the path patterns it covers, the generator to run, and why the generator matters. In the blueprint the list is the `generators` section of `config/harness.yml`; Boswell keeps it in its own file, shown below. Adding or removing a kind needs no code change.
- Before a file is written, the hook refuses a **new** file whose path matches a pattern, and the refusal shows the generator and the reason. An existing file passes.
- The generator runs as a shell command, so the hook on file writes never sees it, and the generator's own output is never refused. For the same reason, the hook does not see a file the agent writes through the shell, such as with `cat > file`. The refusal steers the agent; it is not a lock.
- If the hook cannot read its list, it refuses every new file in the repo and says why. A broken list must not silently allow everything.
- Each generated file marks every decision the agent must still make, with a marker in a comment, such as `TODO(generator):`. A check that runs with the other checks (at commit or in CI) fails while any marker remains, and prints each one with its file and line.

### Set for your repo

- **Which kinds of files.** Pick a kind when the agent has written it by hand and missed part of its pattern, and the pattern can be written as a template. Good first candidates: test files of each type, service or command objects, policies, background jobs. Do not cover every file; a hook that refuses too much teaches the agent to look for a way around it.
- **Your templates.** Write one generator per kind, with Rails' generator support (`bin/rails generate generator <name>`). Put in the template the parts that never change, and put a marker where the agent must decide. Say in the marker what to decide, and cite the rule to follow, as the path of its standards document and the rule's ID: `docs/standards/models.md#scopes`. The starter's generators look up each citation before they write a file, and stop with an error when the rule does not exist.

### Add your own

- **Your own generators.** Each one is a new entry in the list and a new generator; the hook does not change. Rails' built-in generators can be listed too, for kinds of files where they already produce the right shape.

### In Boswell

```yaml
# .claude/create-blocks.yml (excerpt)
blocks:
  - name: test file
    paths:
      - test/models/**/*_test.rb
      - test/controllers/**/*_test.rb
      - test/policies/**/*_test.rb
    generator: bin/rails generate boswell:test <name> --type=<model|form|command|query|helper|view_model|controller|policy>
    why: >-
      The file starts with a marker for each case choice: one it per branch the code takes, with the
      value on each side of a comparison. If the class has a test file, edit that one instead. Then
      decide each generator TODO marker it leaves (bin/generator-todo-check).
```

The hook, `.claude/hooks/pre-edit-create-block.rb`, reads this list and refuses with a message like this one:

```text
create-block: a new test file starts from its generator, not a hand-written file (test/models/visit_test.rb).
Run: bin/rails generate boswell:test <name> --type=<model|form|command|query|helper|view_model|controller|policy>
Why: The file starts with a marker for each case choice ...
Editing an existing file stays allowed. The blocked paths are in .claude/create-blocks.yml.
```

The folder [examples/agent-hooks/new-files-from-generators/](../examples/agent-hooks/new-files-from-generators/) has a working hook, the settings entry, and excerpts of Boswell's hook, list, template and marker check. The folder [examples/agent-session/generator-library/](../examples/agent-session/generator-library/) has working generators for a model and its test file, the base class that looks up the rules they cite, and the marker check.

## The agent cannot stop until done
<!-- concept: cannot-stop-until-done -->

**When it acts:** Agent tries to finish · Claude Code: Stop.

Each time the agent tries to end its turn, a hook checks whether the work is finished: nothing uncommitted, every line of the acceptance checklist ticked, a pull request open with the latest commit pushed, and both statuses passing on that commit. The hook reports the first unfinished item as one sentence that says what to do next, and the agent must continue. When everything is finished, the agent may stop.

This is the center of the design. The agent does not decide that it is finished. The checks do.

### The mistake it prevents

An agent ends its turn when it believes it is done, and it often believes this too early: tests pass on its machine, so it reports success while a file is uncommitted, the branch is not pushed, or CI has failed on the pull request. A person then finds out later and has to start the agent again with "CI is red, fix it". The hook removes that round trip, because the agent cannot end the turn while the pull request is unfinished.

### Keep as is

- The hook runs every time the agent tries to finish, and decides with plain checks, no AI model.
- It checks the items in a fixed order and reports the first one that is unmet, as one sentence that names the next step:
  1. Uncommitted changes: commit or remove them.
  2. An unticked line on the acceptance checklist, or no ticked line at all: deliver it and tick it with proof.
  3. No pull request, or one closed without merging: push and open one, or reopen it.
  4. The latest commit is not on the pull request: push it.
  5. A failed status: fix what it reports and push again.
- The hook also lets the agent stop in these states, because waiting or reporting is the right answer:
  - **The checks are still running.** The agent may stop and wait; the result wakes it again. The hook does not hold it in a loop.
  - **The pull request is merged.** The work is done.
  - **The agent recorded a blocker**, a problem only a person can solve, and reported it.
  - **The same refusal repeats** with no new commit. After a set number of repeats, the hook asks the agent to report what it tried and what stops it, and then lets it stop. Without this, a stuck agent would loop forever.
- The hook acts only when the agent is working on a change, marked by a small state file that the agent writes when it starts a change (in Boswell, the build skill writes it; in the starter, it is the acceptance checklist file itself). A session that is only answering a question is never held.

The exact rule, with example states and the expected answer for each, is in [examples/agent-hooks/cannot-stop-until-done/](../examples/agent-hooks/cannot-stop-until-done/).

The folder also has a working starter, [stop-until-done.rb](../examples/agent-hooks/cannot-stop-until-done/stop-until-done.rb). It asks one method, `done?`, whether the agent may stop. The exit codes, the message, the recorded blocker and the limit on repeats work as they are. `done?` is a stub that returns true, and it is where you write your own checks. The checks in the list above are there as commented code, ready to uncomment.

### Set for your repo

- **The items checked.** The five items above suit a repo that merges through pull requests with two statuses. Name your own statuses, and where the acceptance checklist is stored (Boswell keeps it in a file inside the job's state folder, and copies it into the pull request description).
- **How many times the same refusal may repeat** before the agent may stop and report. Boswell allows three identical refusals on the same commit; on the third, the message asks for a report of what blocks the agent. Too low, and the agent gives up on a fixable problem; too high, and it wastes time and tokens on a problem it cannot fix.

### Add your own

- **Your own finishing items.** Add them to the same ordered list, each with the sentence that names the next step. Examples: every task of a written plan has its commit (Boswell checks this), the pull request has a required label, a deploy preview was looked at.
- **Work that is still running.** If the agent can start work that keeps running after its turn ends, such as a second agent or a long test run, let the agent stop while that work runs; its end will wake the agent again. Boswell checks for both. Claude Code lists this work in the hook's input, as `background_tasks`, and the starter reads it there.

### In Boswell

```ruby
# .claude/hooks/stop-done-loop.rb (excerpt)
line, code = run(dir, File.join(SCRIPTS, "check-done"), "--state", path)
if state["blocker"]
  finish(path) if code.zero?
  exit 0
end
finish(path) if code.zero? && line.match?(/\ADone: PR #\d+ is merged/)
exit 0 if code.zero?
exit 0 if code == 2 # only GitHub's checks are pending: their result arrives as an event that wakes the session

head, = run(dir, "git", "rev-parse", "HEAD")
reason = line
last = state["last_block"] || {}
count = input["stop_hook_active"] && last["reason"] == reason && last["head"] == head ? last["count"].to_i + 1 : 1
exit 0 if count > 3
save(path, state.merge("last_block" => { "reason" => reason, "head" => head, "count" => count }))

if count == 3
  reason = "Stuck: this step blocked three times with no new commit: #{reason}\nSend a stuck report to " \
           "#{state["caller"] || "your caller"} (what you tried, what stops you), record it with " \
           ".claude/scripts/check-done blocker \"<the report>\", then stop."
end
puts JSON.generate({ decision: "block", reason: })
```

Notice the split: the hook only decides whether to stop, and a separate script, `check-done`, finds the first unmet item. The agent can run that script itself at any time and get the same answer. Claude Code sets `stop_hook_active` when the agent is continuing because of an earlier refusal, which is how the hook counts repeats. The folder [examples/agent-hooks/cannot-stop-until-done/](../examples/agent-hooks/cannot-stop-until-done/) has the rule, its examples, the starter hook, an excerpt of `check-done` and the settings entry.

## What follows

The next chapter, [06 · Git hooks](06-git-hooks.md), covers the checks that run when the agent commits and pushes, which the first hook in this chapter keeps the agent from skipping.

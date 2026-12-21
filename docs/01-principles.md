# 01 · Principles

Five ideas shape every part of the blueprint. They come from building Boswell, the Rails app the blueprint is extracted from, with AI agents doing most of the work. This chapter states each idea, the mistake it prevents, and a short example of how Boswell applies it.

## 1. When the agent keeps forgetting a rule, turn the rule into a check

Written instructions guide the agent, but only a check reliably stops a mistake. An agent reads the instruction files at the start of its work. Later, deep in a task, it can still forget a line it read. A check does not forget, because it runs every time.

**The mistake it prevents.** Boswell's instructions said that some kinds of files, such as a new tool class for the app's built-in AI assistant, must be created with a generator, because the generator adds the base class, the translations and a test. Agents kept writing these files by hand and missing one of those parts. The instruction was there. The agent skipped it anyway.

**How Boswell applies it.** A hook now refuses a hand-written file of those kinds, and names the generator. The list of kinds lives in a small configuration file, so adding a kind needs no code:

```yaml
# .claude/create-blocks.yml (excerpt)
blocks:
  - name: agent tool
    paths:
      - app/ai/tools/*.rb
    generator: bin/rails generate boswell:ai_tool <name>
    why: >-
      A tool ships with its base class, its locale keys in every language and a test.
```

## 2. Run each check at the earliest moment that can detect the problem

Refusing a bad file edit costs seconds. Finding the same problem in review costs a full round of fixing, committing and pushing. So each check sits at the first moment in the grid where the problem can be seen. A file that should come from a generator is refused before it is written. A linter error is refused at commit, before it leaves the machine. Only what needs the whole change, such as a review against the requirements, waits for the pull request.

**The mistake it prevents.** When a problem is found only in CI, the agent has already committed and pushed. It waits minutes for the result, fixes the problem, and pushes again. Each extra round costs time and tokens, and a change can need several.

**How Boswell applies it.** Its commit hook runs the linters on the files being committed, with Boswell's own rules for Ruby and for ERB templates. The agent hears about a problem in seconds, before it pushes anything. This is the part for Ruby, shortened:

```bash
# .githooks/pre-commit (excerpt)
if [ ${#RB[@]} -gt 0 ]; then
  if ! (cd "$STAGED_TREE" && bin/rubocop --force-exclusion --fail-level=convention -- "${RB[@]}"); then
    echo "[pre-commit] RuboCop found offenses in the staged content. Run bin/rubocop -A, then $FIX."
    exit 1
  fi
fi
```

The push hook runs the same linters over everything being pushed, and CI runs them on the whole repo, so a problem that slips past one moment is caught at the next. The review of the pull request also has an earlier copy: the agent runs the same code review on its own machine before it pushes. [Chapter 09](09-one-change.md) shows both at work in one real change.

## 3. When a check stops the agent, its message says exactly what to change

A refusal that only says "no" leaves the agent to guess, and a guessing agent often tries a way around the check. A refusal that names the fix lets the agent correct itself without help from a person.

**The mistake it prevents.** A refusal that names the rule but not the next step leaves the agent two choices: try another command that reaches the same result, or stop and ask a person. Neither is what the check wants.

**How Boswell applies it.** The generator hook's refusal names the command to run and the reason:

```text
create-block: a new agent tool starts from its generator, not a hand-written file (app/ai/tools/lookup.rb).
Run: bin/rails generate boswell:ai_tool <name>
Why: A tool ships with its base class, its locale keys in every language and a test.
Editing an existing file stays allowed. The blocked paths are in .claude/create-blocks.yml.
```

## 4. Use code for anything that can be counted, and a second agent only for judgment

Some questions have exact answers. Is there uncommitted work? Is every line of the acceptance checklist ticked? Did both statuses on the pull request, the one for the checks and the one for the review, pass? A short script answers these the same way every time, so a script decides them. Other questions need judgment: does this change deliver what the requirement asks? For those, a separate reviewing agent decides.

The reviewing agent reads its rules from the base branch, the branch the pull request will merge into (usually main), not from the change it is reviewing. A pull request therefore cannot weaken the rules it is judged by.

**The mistake it prevents.** An agent that judges its own work tends to judge in its own favor. It can report a change as finished while a line of the acceptance checklist is still open. A count by a script cannot be talked out of the answer.

**How Boswell applies it.** In CI, a script counts the ticked lines of the acceptance checklist in the pull request description first. With an unticked line, the review fails without starting an AI model. Only then does the reviewing agent read the change, using the rules from the base branch.

## 5. The agent cannot change or bypass the checks

A check the agent can switch off is a suggestion. So the checks protect themselves. A hook refuses git commands that skip the git hooks. Changes to the rule files must be merged by the owner. The rule files are the instruction files, REVIEW.md (the file that tells the reviewing agent what blocks a merge), the harness file `config/harness.yml` (it holds the list of checks, the limits the checks enforce and the approved exceptions to linter rules), and the hooks themselves: the agent hooks with the coding tool's settings file, and the git hooks. (Boswell's own list leaves out the hooks; chapter 07 explains the gap.)

**The mistake it prevents.** When a git hook fails, an agent can commit again with `--no-verify`, which tells git to skip its hooks. The commit then carries the very problem the hook found. The same goes for secrets. A rule that refuses to open the secrets file is easy to get around: `bin/rails runner` runs Ruby inside the app, and that Ruby can read the secrets without opening the file. When Boswell looked at the attempts its agents made to read the app's encrypted credentials, 7 of 19 went through `bin/rails runner`.

**How Boswell applies it.** A hook that runs before every shell command refuses the skip, and says what to do instead:

```text
hook-skip-guard: agents may not skip the git hooks. Fix what the hook reports and run the
command without the skip. Matched: git commit --no-verify
```

## What follows

The next chapter, [The grid](02-the-grid.md), places these ideas on one diagram: where each check runs, and at which moment of a change.

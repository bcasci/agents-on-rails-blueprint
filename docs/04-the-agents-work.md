# 04 · The agent's work and the acceptance checklist

This chapter covers the agent session column of the grid: the steps the agent takes from receiving a task to opening a pull request. It has three concepts. The first is the acceptance checklist, which the agent writes before it edits any code; a hook enforces it before a tool runs (Claude Code: PreToolUse). The second is a separate agent for each task of a large change, at step 3. The third is the agent testing its own work at step 4, before it commits and pushes, so that the checks on the pull request rarely find anything new.

The checklist hook belongs to the first stage of the order in [chapter 10](10-getting-started.md#the-order-to-build-in); testing its own work, with a REVIEW.md, belongs to the next stage. One agent per task belongs to the later stage.

Together they give the agent a clear target, a small enough piece of work at a time, and a way to confirm it reached the target. The later columns check the same work again, but each finds less when these steps are done well.

## Acceptance checklist before any edit
<!-- concept: acceptance-checklist-first -->

**When it acts:** Before a tool runs · Claude Code: PreToolUse, limited to the tools that write files.

Before the agent edits any code, it writes the acceptance checklist: the list of results the change must deliver, one per line, each as an unticked box. A hook (a script the coding tool runs automatically) refuses every file edit in the repo while a change is in progress and its checklist has no line yet. As the agent delivers each result, it ticks the line and adds proof, such as the name of the test that shows it. The checklist then travels with the change: it goes into the pull request description at step 6, and later checks read it there.

### The mistake it prevents

Without a written target, the agent starts coding from its own reading of the task and stops when the code feels finished. Nothing records what "finished" meant, so nothing can confirm it. A requirement that the agent skipped looks the same as one it delivered. The reviewer, person or agent, has to rebuild the target from the issue before it can judge the change.

Writing the checklist first also makes the agent read the requirements before it reads the code. Once it is deep in the code, it tends to treat what the code already does as the requirement.

### Keep as is

- The agent writes the acceptance checklist before editing code.
- A hook refuses file edits until the checklist has at least one line. The refusal tells the agent to write the checklist first, and how.
- Each line names one result, in words a person can check. It is ticked only when the result is delivered, with proof beside it.
- The checklist goes into the pull request description, so the checks that run later read the same list. Work is not finished while any line is unticked (see [the grid](02-the-grid.md#the-loop-that-keeps-the-agent-working)).

The exact rule the hook applies, with example inputs and the expected decision for each, is in [examples/agent-hooks/acceptance-checklist-first/](../examples/agent-hooks/acceptance-checklist-first/). The folder has a working starter of the hook, [pre-edit-acceptance-checklist.rb](../examples/agent-hooks/acceptance-checklist-first/pre-edit-acceptance-checklist.rb).

### Set for your repo

- **Where the checklist is stored.** It needs a home the hook can find while the agent works, and a place in the pull request. Boswell keeps a working copy in a folder per branch under `tmp/`, ignored by git, and copies it into the pull request description between two marker comments. A file in the repo, or the description of a draft pull request opened early, also works. The starter hook uses `tmp/changes/<branch>/checklist.md`. Pick a place that belongs to one branch, so two changes never share a list.
- **When a change is in progress.** The starter hook treats every branch except `main` and `master` as a change. Boswell's hook looks for a state file that its build command writes, so an edit outside a build is never refused.
- **What counts as proof.** Decide what the agent must write beside a ticked line. Boswell asks for the test file and test name that show the result, or a command and its output, or the number of a case from manual testing (QA), where a person or a second agent tries the screens by hand and numbers each case. Name the kinds you accept in your instruction files, so the reviewing agent can hold the agent to them.

### Add your own

- **Extra required lines.** Some repos want the same line on every checklist, such as "summary of the result written for the issue" or "manual testing notes attached". Add them when the checklist is created, or name them in the starter hook's `required_lines` method, which refuses edits until each one is on the list.
- **Where the lines come from.** Boswell fills the first lines from the numbered acceptance criteria of the issue or written requirement, and lets the agent write its own lines only when the issue lists no criteria. If your issues have criteria in a fixed format, copy them the same way.

### In Boswell

```ruby
# .claude/hooks/pre-edit-done-criteria.rb (excerpt)
# Runs before Write, Edit, MultiEdit and NotebookEdit. While a job is open for this
# branch and its done list has no task line, it refuses a write anywhere in the checkout.
dir = input["cwd"] || Dir.pwd
root, status = Open3.capture2("git", "rev-parse", "--show-toplevel", chdir: dir)
exit 0 unless status.success?

root = File.realpath(root.strip)
path = DoneState.path(root, DoneState.branch(dir))
exit 0 unless path && File.exist?(path)
done = File.join(File.dirname(path), DoneState::FILES[:done])
exit 0 if File.exist?(done) && File.read(done).match?(/^[ \t]*[-*] \[[ xX]\]/)

tool = input["tool_input"] || {}
target = File.expand_path(tool["file_path"] || tool["notebook_path"] || "", dir)
exit 0 if target == path || !target.start_with?("#{root}/")

puts JSON.generate({ hookSpecificOutput: {
  hookEventName: "PreToolUse", permissionDecision: "deny",
  permissionDecisionReason: "Write the done list first: the issue's criteria, plain text " \
    "(`.claude/scripts/check-done criteria \"<one>\" \"<two>\" ...`)"
} })
```

In Boswell's code, a "job" is one change in progress, and `done list` is Boswell's older name for the acceptance checklist; a task line is one line of it. Notice that the hook allows every edit when no change is in progress, so it never gets in the way of other work. It looks only for a checkbox line, not for good lines; judging the lines is the reviewing agent's job. It sees only the tools that write files, so a shell command that writes a file passes. Boswell accepts that gap, because the checks at push and on the pull request still read the checklist.

A ticked checklist in a Boswell pull request looks like this:

```markdown
## Done

<!-- done:start -->
- [x] AC1 The phone menu scrolls to the items below the screen — `test/system/navigation_sheet_test.rb` "scrolls the phone menu to the items below the screen"; QA case 2
- [x] AC2 A press outside the phone menu closes it — `test/system/navigation_sheet_test.rb` "closes the phone menu on a press outside it"; QA case 3
<!-- done:end -->
```

The folder [examples/agent-hooks/acceptance-checklist-first/](../examples/agent-hooks/acceptance-checklist-first/) also has a template for the checklist, a [filled-in checklist](../examples/agent-hooks/acceptance-checklist-first/acceptance-checklist.example.md) from the real change that [chapter 09](09-one-change.md) follows, the hook's registration in Claude Code, and the short script Boswell uses to count ticked and unticked lines.

## One agent per task
<!-- concept: one-agent-per-task -->

**When it acts:** Step 3 · Build · Claude Code: no event; the main agent starts each task's agent as a step of its work.

When a change is large enough to have separate tasks, the main agent, the one the person gave the change to, does not write all of it itself. It splits the change into tasks and starts a separate agent for each one. That agent begins with a fresh context: it knows its task and the repo's instruction files, and nothing else of the conversation. It writes the code and the tests for its one task, commits, returns a short report and ends. A small change needs none of this; the main agent writes it.

### The mistake it prevents

An agent that builds a large change in one long session carries everything it read and tried for the first task into the last one. The details of the current task compete with old ones, a rule read at the start is easier to miss, and one task's unfinished idea leaks into another task's code. A separate agent starts each task with only what that task needs. The main agent reads short reports instead of every file and test run, so it can keep the whole change in view.

### Keep as is

- **The main agent owns the whole change.** It writes the acceptance checklist, splits the work, decides the order, answers questions, ticks the lines, runs the review, pushes and opens the pull request.
- **Each task's agent is given everything it needs in its prompt**, because it cannot see the conversation: the task, the lines of the checklist it delivers, the files to start from, what earlier tasks already did, and what it may not touch.
- **It does one task.** Something else it notices goes in its report, not in its commit.
- **It returns a short report:** its commit, the checklist lines it delivered with their proof, the choices it made, its questions, and anything it could not do. It asks instead of guessing. The main agent answers, or asks the person, and starts it again.
- **The same checks apply to it.** The git hooks run on its commits. In Claude Code, the hooks in `.claude/settings.json` that act before a tool runs (Claude Code: PreToolUse) also run for the agents that the main agent starts.

### Set for your repo

- **When to split.** Boswell splits only a change that has a written plan with a list of tasks. The main agent writes a small change itself.
- **One after another, or side by side.** Start with one after another, in the same copy of the repo. Side by side is faster, but each agent then needs its own copy (a git worktree), and the main agent must merge the results. Only tasks that change different files suit it. In Claude Code, such a copy starts from the default branch unless a setting says otherwise, so it would miss the earlier tasks' commits.
- **What the agent may use.** Give it only the tools the task needs. The starter can edit files and run commands, and its instructions tell it never to push or merge. You can also choose a smaller, cheaper model for it.

### Add your own

- **Agents for other kinds of task**, defined the same way: one that tests screens, one that only reads the code and answers a design question. Give an agent that only reads no tool that edits files.
- **A written plan.** A file that lists the tasks, which task depends on which, and the files each one changes. A new session can then see what is left.

### In Boswell

In Boswell, the main agent of a planned change starts one `boswell-coder` agent for each code task. This is what its instructions say:

```markdown
<!-- .claude/skills/boswell-build/SKILL.md (excerpt, shortened) -->
- `code`: one `boswell-coder` through the Agent tool. Its prompt names the spec, the plan, the task id,
  the base, and says: build only this task, by `boswell-code-writer`, and commit with the trailer
  `Task: T<n>`. A task alone runs in this checkout. Tasks side by side: commit first, then one Agent
  call per task in one message, each with `isolation: "worktree"`. When all have returned, merge
  each task's branch into the build branch in task order with `git merge --no-ff <branch>`, which keeps
  its `Task:` commit. A merge conflict stops the build: report the files and the tasks to the caller.
```

A spec is Boswell's written requirement for a change, and a trailer is a line at the end of a commit message. Notice the trailer: it marks which task a commit finished, so a build that was interrupted skips the finished tasks when it starts again. The coder returns product and design questions to the main agent, which asks another agent: one for product questions, or one for design questions.

The folder [examples/agent-session/one-agent-per-task/](../examples/agent-session/one-agent-per-task/) has a starter agent definition, `coder.md`, a template for the prompt the main agent gives it, and part of Boswell's own definition.

## The agent tests its own work
<!-- concept: agent-tests-own-work -->

**When it acts:** Step 4 · Check, before each commit and push · Claude Code: no event; the agent runs it as a step of its work. In Boswell, the script the agent uses to push and open the pull request refuses until the review has run.

Before the agent commits, it runs the tests of what it changed. Before it pushes, it runs the same review the pull request will get, against REVIEW.md, the file that says what counts as a problem that blocks a merge. Any failure or blocking finding sends the agent back to building. The aim is that CI and the reviewing agent on the pull request confirm the work instead of finding its problems.

### The mistake it prevents

Each problem found only on the pull request costs a full round: a fix, a commit, a push, and several minutes of waiting for CI and the review. A change can need several rounds, and each one costs time and tokens.

Two cases from Boswell show the kind of problem this step catches. First, a change edited the text on a screen, and its own tests passed, but an older test in another file still expected the old text. CI found it after the push. Boswell's instructions now tell the agent to search the tests for every string it changed, old and new, and run each file the search finds. Second, the agent ran the local review and the full test suite at the same time in one checkout. They shared the test databases, and the run reported hundreds of failures that did not exist when each ran alone. The instructions now say to run them one after the other.

### Keep as is

- The agent runs the tests of the files it changed after each change, and reads the exit code of the test command for pass or fail.
- Before every push, the agent runs the code review the pull request will get, with the same instructions (REVIEW.md) and on the latest commit. It fixes each blocking finding, or answers it with a reason when a fix would be wrong.
- A failure sends the agent back to step 3. It does not push work it knows fails.
- The checks on the pull request still run. Testing its own work makes them faster to pass; it does not replace them.

### Set for your repo

- **Which tests run.** Choose what the agent runs while it works and what it runs once at the end. Boswell runs only the test files of changed code during the work, plus every test file that mentions text the change touched. The full suite runs in CI, through `bin/ci`, the CI run, on each pushed commit. A small repo can run the full suite every time.
- **Which reviews run.** Choose the reviews the agent runs before a push. Boswell runs the code review step of CI's review, the same script, given the pull request's draft description, so the local review judges the code by the same REVIEW.md. The count of the acceptance checklist and the line-by-line check against the requirements run only in CI; the push script counts the checklist too. If your CI has no review yet, start with a review against REVIEW.md alone. The REVIEW.md template is with the review in CI, in [examples/ci-and-pull-request/review-by-second-agent/](../examples/ci-and-pull-request/review-by-second-agent/REVIEW.template.md); chapter [07](07-ci-and-pull-request.md#review-by-a-second-agent) explains it.

### Add your own

None of these three is needed on day one. Chapter [10](10-getting-started.md#later-when-the-repo-shows-the-need) says when each is worth adding.

- **A check for repeated database queries.** A tool such as Bullet or Prosopite reports a query that runs once per row of a list. Run it in the test suite so the agent sees the report before it pushes. A starter that uses Prosopite, with the failure an agent sees, is in [examples/agent-session/agent-tests-own-work/](../examples/agent-session/agent-tests-own-work/README.md#turning-on-the-check-for-repeated-queries). It fails any test in which a query repeats, and the failure names the query, the line that ran it and a likely fix.
- **Mutation testing.** A mutation testing tool changes the code one small step at a time and runs the tests after each change. A change the tests do not notice shows a missing test. It is slow, so Boswell's agent runs it before the push only on the lines the change touched, and puts the result in the pull request description as advice that blocks nothing.
- **An agent that tests screens.** A second agent opens each changed screen at desktop and phone sizes, in each state (loaded, empty, many items, an error), and records what it saw with screenshots. Its case numbers can serve as proof on the acceptance checklist, as in the example above.

### In Boswell

Boswell's agents push and open the pull request through one script, `.claude/scripts/build-gh`. It refuses until the local review has run on the latest commit, and until the acceptance checklist has no unticked line:

```bash
# .claude/scripts/build-gh (excerpt)
publishable() {
  local count mark
  if [ -n "${CLAUDE_CODE_SESSION_ID:-}" ] && ! context_only "$3"; then
    mark="$(cat "$(git rev-parse --show-toplevel)/tmp/build/jobs/$4/reviewed" 2>/dev/null)"
    [ "$mark" = "$4 $(git rev-parse HEAD)" ] || { clean_base_merge "$3" && [ "$mark" = "$4 $(git rev-parse HEAD^1)" ]; } ||
      { echo "run the boswell-review skill first: it runs .claude/scripts/review-before-push on HEAD"; return 1; }
  fi
  render "$1" "$2" "$4" || { echo "could not render the PR body"; return 1; }
  count="$("$ROOT/.claude/scripts/done-count" "$1")" ||
    { echo "the done list is not done: $count; check each box, or record why with check-done blocker \"<why>\""; return 1; }
}
```

Notice that the review leaves a mark naming the commit it reviewed. A new commit needs a new review, so the agent cannot review once and keep changing the code. The review script writes the mark when it finishes, not the agent. More excerpts, including the test steps from Boswell's instructions and part of its REVIEW.md, are in [examples/agent-session/agent-tests-own-work/](../examples/agent-session/agent-tests-own-work/).

## What follows

The next chapter, [05 · Agent hooks](05-agent-hooks.md), covers the checks the coding tool runs while the agent works: refusing unsafe commands, new files from generators, and the loop that keeps the agent working until the checks pass.

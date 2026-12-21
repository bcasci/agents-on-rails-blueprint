# 09 · One change from start to merge

The chapters before this one each cover one column of the grid. This chapter follows a single change through all of them, row by row, from the task to the merge. It shows which check acts at each step, what the agent sees when a check refuses, and what the agent does next.

The change is an invented one, in an invented Rails app that keeps customers and their orders. The steps and the checks are the ones Boswell uses. The refusal messages are shortened.

## The task

A person opens an issue: "Show each customer's last order date on the customers page. Show 'No orders yet' for a customer who has none." They give it to an agent and leave.

## 1 · Session starts

The coding tool starts the session and loads the root instruction file, AGENTS.md. The agent learns the stack, the command for the tests, the command that runs every check, and the rule to read the standards index before designing anything ([chapter 03](03-instructions.md)).

At the same moment, an agent hook runs (Claude Code: SessionStart). It tells git to use the repo's own hooks folder, so the commit and push hooks will run even though this is a fresh copy of the repo ([chapter 06](06-git-hooks.md#checks-at-commit-and-push)).

The agent opens the standards documents for views and for tests, because the change touches a page and needs a test.

## 2 · Write the acceptance checklist

The agent tries to edit the customers page first. A hook refuses the edit before the tool runs (Claude Code: PreToolUse), because no acceptance checklist exists for this change yet:

```text
Write the acceptance checklist first: one line per result this change must deliver, as "- [ ] <result>", in tmp/changes/last-order-date/checklist.md. Then edit the code.
```

The agent goes back to the issue and writes two lines, both unticked:

```markdown
- [ ] The customers page shows the date of each customer's last order
- [ ] The customers page shows "No orders yet" for a customer with no order
```

Now the hook allows edits ([chapter 04](04-the-agents-work.md#acceptance-checklist-before-any-edit)).

## 3 · Build

The agent needs a test file for the customers page. It tries to write `test/controllers/customers_controller_test.rb` by hand. That file does not exist yet, and test files are one of the kinds that must come from a generator, so a hook refuses before the tool runs:

```text
create-block: a new test file starts from its generator, not a hand-written file.
Run: bin/rails generate app:test customers --type=controller
```

The agent runs the generator. The new file has a marker where the agent must decide the cases, and the agent replaces it with two tests, one per line of the checklist ([chapter 05](05-agent-hooks.md#new-files-come-from-generators)). Then it writes the code: a method on the customer model and two lines in the view.

## 4 · Check

The agent runs the tests of the files it changed. One fails, although the page shows the right dates. The page asks the database for the orders of one customer at a time, and a check in the test suite fails any test in which a query repeats like that:

```text
N+1 queries detected (0.3ms):
  SELECT "orders".* FROM "orders" WHERE "orders"."customer_id" = ?
  SELECT "orders".* FROM "orders" WHERE "orders"."customer_id" = ?
Possible fix:
  Customer.includes(:orders) where the customers are loaded, at app/views/customers/index.html.erb:11
```

The agent makes the controller load all the orders in one query, and the tests pass ([chapter 04](04-the-agents-work.md#the-agent-tests-its-own-work)).

As its instructions say, it also searches the tests for the text it changed on the page. The search finds an older system test (a test that drives a browser) of the customers page, which expected the page's old layout. The agent runs it, and it fails. The agent fixes that test and runs both files again. They pass ([chapter 04](04-the-agents-work.md#the-agent-tests-its-own-work)).

## 5 · Commit

The agent ticks both lines of the checklist, each with the name of the test that proves it. Then it commits. Git runs the commit hook, which runs RuboCop on the staged files. RuboCop finds a long line, and git refuses the commit:

```text
RuboCop found problems in the staged files. Run bin/rubocop -A, then stage the fixes.
```

The agent could add `--no-verify` to skip the hook. Before that shell command runs, the agent hook that refuses unsafe commands would stop it ([chapter 05](05-agent-hooks.md#refusing-unsafe-commands)). So the agent runs the fix, stages it and commits again. The commit passes ([chapter 06](06-git-hooks.md#checks-at-commit-and-push)).

## 6 · Push and open a pull request

Before the push, the agent runs the same review the pull request will get, against REVIEW.md, on the final commit, and the review finds nothing that blocks. It does not run the full CI run, `bin/ci`: CI runs it after the push.

The agent pushes. The push hook checks everything being pushed, and passes. The agent opens a pull request with the acceptance checklist in its description. CI starts two workflows: the checks, and the review ([chapter 07](07-ci-and-pull-request.md)).

## 7 · Wait for the checks

The agent tries to finish. The hook that runs when the agent tries to finish (Claude Code: Stop) finds that both statuses are still running, so it lets the agent stop and wait ([chapter 05](05-agent-hooks.md#the-agent-cannot-stop-until-done)).

The checks pass. The review fails. The reviewing agent opened the test named beside the second line and found that every customer in it has an order, so the page never shows "No orders yet". The line is ticked, but its proof does not prove it.

The failed status wakes the agent. If it tries to finish now, the hook refuses:

```text
review failed: fix what it reports, commit, and push.
```

The agent fixes the test so that one customer has no order, runs it, commits and pushes. Both workflows run again on the new commit. Both pass.

## 8 · Merge

In this app, the owner lets agents merge a green pull request into main. (Boswell's agents wait for the owner's go-ahead to merge into main; chapter 07 explains the choice.) The agent asks the merge script to merge. The script reads both statuses on the latest commit, counts the checklist again, and checks that the change touches no rule file. Everything passes, so it merges that exact commit ([chapter 07](07-ci-and-pull-request.md#merge-rules)).

The hook that runs when the agent tries to finish sees a merged pull request, and the agent stops. Nothing is deployed; deploying is a separate step.

## What the person did

The person wrote the issue and read the result. They did not tell the agent that a test failed, that RuboCop failed, or that the review failed. Each check found its problem at the earliest moment it could, and said what to do. The refusals before the push each cost seconds. Only the review finding cost a full round of pushing and waiting.

## Every week, separately

A week later, the weekly cleanup measures the whole test suite. The older system test the agent fixed is among the slowest, because it opens a browser to check a few lines of text. The cleanup's agent opens a small pull request that proves the same results in a controller test and removes the system test. That pull request goes through the same eight steps ([chapter 08](08-weekly.md)).

## What follows

The last chapter, [10 · Getting started](10-getting-started.md), says which parts to build first in your own repo, what the owner does, and how to tell that the design is working.

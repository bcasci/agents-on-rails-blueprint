# 08 · The weekly cleanup

The checks in the other chapters look at one change at a time. Some problems never show up in any single change: the test suite gets a little slower each week, a test fails now and then for no clear reason, old code stops being called, and the same logic gets copied into a third place. This chapter covers the weekly job that looks for those problems across the whole repo. It sits in the bottom row of the grid, in the CI and pull request column, and it acts on a schedule (a timer in CI, not a moment in the agent's coding tool, so it has no Claude Code event).

The chapter also explains how the rules themselves stay current, since a weekly look at the repo is also a weekly look at whether the rules still fit it.

## Weekly cleanup
<!-- concept: weekly-cleanup -->

**When it acts:** On a schedule · a scheduled GitHub Actions workflow, once a week. No Claude Code event.

Once a week, a scheduled job runs on the main branch, separately from any change. Plain code measures the repo and lists what crossed a limit. In Boswell that is slow test files, flaky tests (tests that fail and pass on the same code), the ratio of test code to app code, new copies of the same code, code that nothing seems to call, and tests that miss a deliberate bug (mutation testing, described under "Add your own"). The job writes these findings into one issue. Then an agent reads the findings, decides which ones deserve a change, and opens a few small pull requests. A person reviews and merges each one. The job itself never fails because of a finding, and it never merges anything.

### The mistake it prevents

Without a weekly look, slow decay goes unnoticed because no single change causes it. Each change adds a few seconds to the test suite, or one more test that repeats another, and each one passes its checks. After a few months the suite is slow, nobody trusts a failure from the flaky tests, and the agent spends its time waiting for tests or working around old code.

The opposite mistake is just as real. A tool that reports dead code (code that nothing calls) cannot see a method that is called by a name built at run time, which Rails does often. If the agent deleted every method such a tool listed, it would break the app. So the weekly job treats every finding as a lead to check, not as an order.

### Keep as is

These parts of the idea are the same in every repo.

- **Code measures; the agent judges.** Plain code, with no AI model, decides whether a number crossed its limit. The agent only decides what to do about a finding, after reading the code and the tests. This is principle 4 in [Principles](01-principles.md).
- **One issue, not many.** All findings of the week go into one open issue. The next week updates the same issue, and a clean week closes it. People do not have to sort through a pile of automatic issues.
- **A few small pull requests.** The agent opens only a handful of pull requests a week, each small enough for a person to review in a few minutes. Each pull request goes through the same checks and review as any other change (chapter [07 · CI and the pull request](07-ci-and-pull-request.md)).
- **A person merges.** The cleanup pull requests wait for a person. Cleanup is easy to get subtly wrong, such as removing a test that looked like a repeat but was not.
- **Keeping a finding on purpose needs a reason and an end date.** Sometimes a finding is right but the code should stay as it is. The agent or a person records it as an exception in the `exceptions` section of `config/harness.yml`, with a one-line reason and the date it ends. The harness file is a rule file, so the owner merges each new exception. When the date passes, the finding counts again, so a decision to leave something alone is looked at again later instead of being forgotten. The same section holds the owner's approvals to turn off a custom linter rule in one file (chapter [06](06-git-hooks.md#add-your-own)).
- **The cleanup cannot change the rules.** Plain code checks each cleanup change before it is pushed, and refuses one that touches CI, the agent's own settings, or the rule files. A cleanup can make the code meet the rules; it cannot loosen them.
- **Never hide a failing test.** A flaky test gets its cause fixed, such as a dependence on the clock or on the order the tests run in. The agent never skips, retries or deletes it to make the run pass. When no fix holds, it becomes a short exception, so it comes back soon.

### Set for your repo

- **What it looks for.** Start with the problems your team already complains about. Common choices are slow test files, flaky tests, the ratio of test code to app code, system tests (tests that drive a browser) as a share of all tests, dead code, copied code, design problems reported by a tool such as reek, and the list of recorded existing problems from your linter. Add a number only when you know what you would do when it crosses its limit.
- **The limits.** Pick each limit from where the repo is today, not from an ideal, and keep it in the `limits` section of `config/harness.yml`. Boswell flags a test file slower than 60 seconds, a ratio above 1.4 lines of test per line of code, and system tests above 3% of all tests. The ratio of 1.4 is a target, below the limit of 1.65 that fails a change (chapter 06), so the weekly job flags drift before any change fails. Some findings have no fixed limit; the job compares them with last week's numbers and flags only what is new.
- **When the agent starts.** The measuring needs no AI model and no credential, so you can run it alone from the first week, and a person or an agent works from the issue. The starter workflow keeps the agent's step in comments, with the credential it needs and the steps to turn it on.
- **How often it runs.** Weekly suits most repos: often enough that each week's list is short, and rarely enough that the cost of the run is small. Boswell runs it on Monday morning, before people start the week.
- **How many pull requests it opens.** Set a number a person can review in one sitting. Boswell allows at most five a week.
- **How long an exception lasts.** Boswell gives a flaky test 7 days and anything else at most 90.

### Add your own

- **Dependency updates.** A weekly job is a natural place to update gems and JavaScript packages, one small pull request each, with the same checks and the same person merging.
- **Mutation testing.** A mutation testing tool makes small deliberate bugs in the code, one at a time, such as turning `>` into `>=`, and runs the tests against each one. A deliberate bug that no test catches points at a missing test. Run on the whole repo it is too slow for every change. Boswell's agent runs it on the lines each change touched (chapter [04](04-the-agents-work.md#the-agent-tests-its-own-work)), and the weekly job runs it once on all the code merged that week. Boswell uses Mutineer for both.
- **Other cleanups.** Anything that drifts slowly fits here: unused translation keys, unused database columns, old feature flags, or the oldest entries in the list of recorded existing problems, cleared one rule at a time.
- **Report-only jobs.** Some tools are too unsure to act on automatically. Run them on the same schedule and keep their output as a report for a person to read. Boswell also runs its dead-code finder, Debride, in a report-only job an hour before the main job. The main job runs it again and flags only the names that are new since last week.

### In Boswell

Boswell calls its weekly job the health sweep. The workflow measures first and starts the agent only when something tripped.

```yaml
# .github/workflows/health-sweep.yml (Boswell), cut down
on:
  schedule:
    - cron: "0 7 * * 1" # Monday 07:00 UTC, after Debride
  workflow_dispatch:

jobs:
  sweep:
    steps:
      - name: Measure
        id: measure
        run: bin/health-sweep tmp/health/now tmp/health/last/state.json

      - name: Open the cleanup PRs
        if: steps.measure.outputs.tripped == 'true'
        run: .claude/scripts/health-sweep-fix "${{ steps.measure.outputs.issue }}" tmp/health/now/findings.json
```

The measuring script, `bin/health-sweep`, is plain Ruby. It writes the findings and keeps this week's numbers, so that next week can flag only what is new. The second script runs the agent once to choose at most five items, then once per item in a separate copy of the code. Before it pushes an item, plain code refuses the change if it touches `.github/`, `.claude/` or a rule file.

```ruby
# lib/health_sweep.rb (Boswell)
def refusal(files, owner_files)
  return "the change is empty" if files.empty?

  forbidden = files.grep(Regexp.union(HARNESS, owner_files))
  "it changes #{forbidden.join(", ")}, which a cleanup PR may not change" if forbidden.any?
end
```

Notice that the agent never decides whether a number is too high, and never decides whether its own change may go out. It only decides what to change. The full excerpts, the exceptions file and the skill the agent follows are in [examples/ci-and-pull-request/weekly-cleanup/](../examples/ci-and-pull-request/weekly-cleanup/).

### A starter to run

The same folder has a starter that runs as it is: a measuring script, saved as `bin/weekly-cleanup`, and its workflow. It looks for two things:

- **Slow tests.** It runs the test suite, reads the time of each test, and lists the ones slower than `slow_test_seconds` in the `limits` section of `config/harness.yml` (one second when there is no such limit).
- **Approved exceptions past their end date**, from the `exceptions` section of the same file. An exception hides its finding up to and including its end date. After that date, both the exception and the finding are listed. If you also run the starter `bin/check-exceptions` in CI, any exception past its end date, one for a weekly finding included, fails the CI run too.

It writes them to one issue that the workflow keeps: the first run with findings opens it, the next run updates it, and a clean run closes it. The job fails only when it could not measure or could not write the issue, never because of a finding. The workflow also runs when the job itself or `config/harness.yml` changes on the main branch, so you see the effect of a new limit at once. To look for more, add a method that returns a list of findings at the marked place in the script. A second one, for long files, is there in comments.

## How the rules stay current

The rules the agent follows are files in the repo: the instruction files, the standards documents, REVIEW.md, the linter settings and the limits. Some of these are rule files, which only the owner merges ([terms](terms.md)); the others go through the normal review. Like the code, they drift. A rule can be ignored by new code, outgrown by the repo, or replaced while its old wording lingers in a file the agent still reads. Boswell keeps them current in four ways. The first three run in the weekly job.

1. **New code is read against the standards every week.** The weekly job hands the agent the list of app files merged that week. The agent reads them against the standards documents that govern them, and opens a cleanup pull request for a clear break of a written rule. A matter of taste is not a finding. This catches what each change's review missed, and it shows where a rule is unclear: if the agent keeps finding the same break, the rule probably needs rewriting.
2. **Limits and recorded problems only shrink.** Each week the agent may fix the code behind the entries for one linter rule and remove those entries from the list of recorded existing problems, which is not a rule file. It may never add an entry or raise a limit, and it cannot change a rule file at all. Chapter [06 · Git hooks](06-git-hooks.md#numbers-that-only-improve) describes these numbers that only improve.
3. **Exceptions expire.** Every finding kept on purpose has an end date, and the weekly issue lists every exception with its date. (Boswell keeps its exceptions in their own file, which any session may add to; the blueprint puts them in `config/harness.yml`, which only the owner merges.) When the date passes, the finding comes back and someone decides again.
4. **Retired rules are checked for.** When a rule is retired or its wording changes, the old sentence goes on a list of retired sentences, a plain text file in the repo. A check in CI fails when any of them appears in a file in the repo. Without it, an old instruction in a forgotten file can keep steering the agent long after the rule changed.

Boswell also checks its context documents on every change, in CI. This version of the blueprint does not cover those checks yet:

- the standards index still matches what its script generates from each document's description line;
- each document or section that a custom linter rule cites still exists;
- each folder's README lists every file in the folder, and no file listed in a file of limits grows past its limit;
- REVIEW.md says that a change to a context document blocks only on a contradiction between two rules or a broken reference.

None of these change a rule on their own. The cleanup cannot touch the rule files (principle 5 in [Principles](01-principles.md)). When the weekly findings show that a rule itself is wrong, a person changes it, and only the owner merges that change.

## What follows

The next chapter, [09 · One change from start to merge](09-one-change.md), follows a single change across every column of the grid.

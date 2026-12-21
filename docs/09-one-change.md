# 09 · One change from start to merge

The chapters before this one each cover one column of the grid. This chapter follows a single change through all of them, row by row, from the task to the merge. It shows which check acted at each step, what the agent saw when a check refused, and what the agent did next.

The change is a real one, made by an AI agent in Boswell. It comes from three records: the transcript of the agent's session, the pull request, and the commits with their statuses on GitHub. Four things to know before you read it:

- **What was removed:** the names of people and of the interface library, issue and pull request numbers, dates, clock times, and the names of the menu's items. Times are given as minutes since the request.
- **What was shortened:** the request, the messages and the code. A cut inside a message is marked with `...`.
- **What was renamed:** Boswell's own names for its two statuses are replaced with `ci` and `review`, and its own name for the acceptance checklist is not used.
- **What is not recorded:** where the record shows nothing for a step, the text says "not recorded". Real work is also less tidy than the grid, and the chapter says where this change left it.

## The task

The owner wrote to the agent, in short: the slide-out menu no longer scrolls on a small screen, and it closes only when you click one of its items. A second message, less than a minute later, added that a click outside the menu should close it, and that something had broken this recently without being caught.

There was no written issue, only these two messages.

## 1 · Session starts

The setup of the agent's machine pointed git at the repo's own hooks folder, so the commit and push hooks would run in this fresh copy ([chapter 06](06-git-hooks.md#checks-at-commit-and-push)). Boswell also has an agent hook that does the same when the session starts (Claude Code: SessionStart); whether it ran is not recorded.

The agent looked for the cause first. It read the history of the menu's files, opened the menu in a test browser at phone size, and compared the current code with an older version. An upgrade of the interface library had brought a style with the same name as the menu's own, and that style took over the menu's layout. The account menu, which is built the same way, had broken too.

Before it wrote code, the agent opened the standards documents on the design system and on views ([chapter 03](03-instructions.md)). It opened the one on testing before it wrote the tests.

## 2 · Write the acceptance checklist

**This change left the grid here.** The agent wrote its acceptance checklist about 12 minutes after the request, when the code was written and committed, not before its first edit.

Boswell's hook that refuses such an edit (Claude Code: PreToolUse) did not act, for two reasons. It acts only while a change started with Boswell's build command is open, and the record shows no such command. It also sees only the tools that write files, and this agent wrote its files with shell commands. [Chapter 04](04-the-agents-work.md#acceptance-checklist-before-any-edit) describes both limits. The blueprint's starter hook does not have the first one: it treats every branch except main as a change.

Step 6 shows what an earlier checklist might have caught.

## 3 · Build

The agent rebuilt both menus in the way the library's documentation describes, and added the code that closes a menu on a click outside it. Then it wrote three system tests (tests that drive a browser) and ran them. One failed: it read the scroll position before the menu had finished scrolling. The agent made the test wait, and all three passed.

It then put the old code back for one run, to see whether the tests would have caught the bug. All three failed on the old code, as they should.

The hook that requires generators ([chapter 05](05-agent-hooks.md#new-files-come-from-generators)) had nothing to refuse. System tests are not on Boswell's list of files that must come from a generator.

## 4 · Check

The agent ran one group of the CI run on its own machine: the linters and other checks that need no tests. It took 75 seconds and failed. One finding came from a linter rule Boswell wrote for itself, a custom rule for ERB templates:

```text
app/views/layouts/navigation/_mobile_drawer.html.erb:3 — boswell-erb-branch-length — The `if` branch is 26 lines,
over 20. Render a partial named for that state from the branch (docs/standards/views.md "Rules").
```

The rule keeps long `if` branches out of views. Its message names the fix and the standards document that explains it. The agent moved the `if` out of the template, to the line that renders it. It ran the group again, and it passed ([chapter 06](06-git-hooks.md#add-your-own) has custom rules to copy).

## 5 · Commit

The agent committed. The commit hook ran RuboCop on the Ruby and ERB files, two checks of the translations, and the ERB linter with Boswell's four custom rules. All passed, because the agent had already fixed what they would have refused ([chapter 06](06-git-hooks.md#checks-at-commit-and-push)).

No attempt to skip the hook is recorded.

## 6 · Push and open a pull request

Before the push, the agent tried the screens by hand, through a browser it controlled: five cases, on a phone-sized and a desktop-sized screen, each with a screenshot. All five passed. It wrote the pull request description, with the acceptance checklist in it.

Then it ran the review the pull request would get, on its own machine ([chapter 04](04-the-agents-work.md#the-agent-tests-its-own-work)). The review took about two and a half minutes and failed, with two findings that block a merge:

- The test of the account menu repeated in a slow browser test what the test of the phone menu already proved.
- A comment in the code promised that a press that starts inside the menu and ends outside it does not close the menu. No test covered that.

The second finding is a result nobody had written down. A checklist written before the code might have held it. The agent wrote the missing test, removed the code it protects to see the test fail, and put the code back. It replaced the repeated browser test with a small one that reads the page's HTML.

It ran RuboCop on the two test files, and another of Boswell's custom rules refused the new test:

```text
test/integration/account_menu_test.rb:12:21: Boswell/NoClassSelectorInTest: Key on the control name, a dom_id or
turbo-frame id, or visible text, not the class .sheet (docs/standards/testing-by-tier.md, Selectors).
```

The test found the menu by its CSS class, which changes when the design changes. The agent removed the class from the test and kept the menu's ID. It added a line for the new result to the acceptance checklist, committed, and ran the review again: no blocking finding.

The agent pushed. GitHub answered the request to open the pull request with a server error several times, and the agent tried again until it worked, about 20 minutes after the request. The checklist in the description had four ticked lines. This is one of them:

```markdown
- [x] AC3 A press that starts inside the menu and is released outside it keeps it open — `test/system/navigation_sheet_test.rb` "keeps the phone menu open when a press inside it is released outside it"
```

[All four are in the examples](../examples/agent-hooks/acceptance-checklist-first/acceptance-checklist.example.md).

## 7 · Wait for the checks

CI started both workflows ([chapter 07](07-ci-and-pull-request.md)). The agent set a timer to look at the pull request again in 30 minutes, and an agent hook refused it before the tool ran (Claude Code: PreToolUse):

```text
A check-in timer over 15 minutes leaves the session idle long after its work is done. Wait on an event: after
subscribe_pr_activity, the PR's CI and review events wake the session; ... Use a timer only when nothing else applies,
and match it to the expected duration (CI takes about 8 minutes).
```

This hook is one of Boswell's own additions. The agent had already asked GitHub to tell it about the pull request, so it set a 15-minute timer as a backup and ended its turn. Boswell's hook for the moment the agent tries to finish (Claude Code: Stop) is not in the record: nothing shows it refusing or allowing a stop.

Three minutes after the checks started, the `review` status failed and woke the agent. The count of the checklist passed, and so did the comparison of each line with the code. The code review found two problems in the small new test:

- Its class had the same name as a class in another test file. CI runs those two folders in separate jobs, so CI would have stayed green, but anyone who ran the whole test suite at once would have seen it crash.
- Its name said that it proved the menu closes. It only proved that the menu is connected to the code that closes it.

The review on the agent's own machine had passed this same commit. A review by an AI model does not find the same things every time, which is one reason to run it in both places.

The agent moved the test into the existing file under an exact name, and checked that it fails when the connection is removed. It committed, ran the review again on its own machine, and pushed. The review passed about a minute after it started, and `ci` passed five minutes after it started. The agent told the owner that the pull request was ready.

## 8 · Merge

In Boswell, an agent waits for the owner before it merges into main. The owner answered that it could merge, and deploy once main was green. The agent ran the merge script with the pull request's number and the exact commit. The script reads both statuses on that commit, counts the checklist again, and refuses a change to a file that only the owner may merge ([chapter 07](07-ci-and-pull-request.md#merge-rules)). It merged 36 minutes after the request.

CI ran again on main and passed. Then the agent ran the deploy command the owner had asked for, and reported that the fix was live.

## What each check caught

| Where | What it stopped | What the agent did |
| --- | --- | --- |
| The agent's session, before the commit | A long `if` branch in a view, by a custom linter rule | Moved the `if` |
| The agent's session, before the push | A repeated test and a missing test, by the review | Replaced one, wrote the other |
| The agent's session, before the push | A test tied to a CSS class, by a custom linter rule | Used the ID |
| Agent hook, before a tool runs | A timer that would have left the session idle | Set a shorter one |
| CI and the pull request | A clash of class names and a misleading test name, by the review | Moved and renamed the test |

The git hooks refused nothing, because the agent had run the same linters just before.

The person wrote the request and said when to merge. They did not tell the agent that a linter failed, that a test was missing, or that the review failed. The findings before the push cost seconds or a few minutes each. The finding on the pull request cost one more round of pushing and waiting. [Chapter 10](10-getting-started.md#signs-it-works) shows how to read those numbers from GitHub.

## Every week, separately

No weekly cleanup that touches this change is recorded. [Chapter 08](08-weekly.md) describes what that job looks for.

## What follows

The last chapter, [10 · Getting started](10-getting-started.md), says which parts to build first in your own repo, what the owner does, and how to tell that the design is working.

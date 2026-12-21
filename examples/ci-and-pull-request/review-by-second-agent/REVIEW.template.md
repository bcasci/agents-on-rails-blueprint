<!--
REVIEW.md: a template. It tells the reviewing agent which problems block a merge.
The agent runs the same review on its own work before each push (chapter 04), and CI runs it
again on the pull request (chapter 07). Both read this one file.
Keep the blocking list short and exact: every item should be something a reviewer can show with
a file and line number. Fill each [FILL: ...] and delete this comment.
REVIEW.md is a rule file: only the owner merges a change to it.
-->

# Review instructions

## What blocks a merge

Only a blocking finding stops the merge. Report every place the change breaks a rule, each with the rule it breaks, not one example. A finding blocks when the change causes one of these:

- a bug the change introduces, such as a broken boundary case or a migration that loses data;
- a result that contradicts the requirements or a line of the acceptance checklist;
- a behavior change with no test, or with a test that passes without the change;
- a missing permission check on a production route ([FILL: how this repo checks permissions, such as "a controller action with no Pundit authorization"]);
- [FILL: the data rule your app must never break, such as "a query on customer data that is not limited to the current account"];
- a broken rule in [FILL: the standards documents whose rules must block, such as docs/standards/code-style.md].

Everything else is a suggestion: wording, naming, style, and a refactor the reviewer merely prefers. A suggestion never blocks.

## Always check

- [FILL: one thing the reviewer must look at in every change, such as "code that only runs in development stays behind its guard"]

## Judge against the requirements

The requirements are [FILL: the issue the pull request closes, a spec file, or the description itself], and the acceptance checklist in the pull request description. A choice the requirements leave open does not block.

## Do not report

- What the checks already catch: [FILL: the linters and scanners that run in CI, such as RuboCop and Brakeman], and failing tests.
- A problem on a line the change did not touch, unless a production path reaches it. Say that it is outside the change; it does not block.
- A decision recorded in the pull request description, unless the code no longer matches it.

## Evidence

Each finding about behavior cites the file and line it rests on, not a guess from a name. Quote the line that could disprove the finding too.

<!--
REVIEW.md: a template. It tells the reviewing agent which problems block a merge.
Keep the blocking list short and exact. Fill each [FILL: ...] and delete this comment.
Only the owner merges a change to this file.
-->

# Review instructions

## What blocks a merge

Only a blocking finding stops the merge. Report every instance, with the rule it breaks. A finding blocks when the change causes one of these:

- a bug the change introduces, such as a broken boundary case or a migration that loses data;
- a result that contradicts the requirements or a line of the acceptance checklist;
- a missing permission check on a production route ([FILL: your authorization library, such as Pundit]);
- [FILL: the data rule your app must never break, such as "a query that reads another account's records"];
- a behavior change with no test, or with a test that passes without the change;
- [FILL: any other rule from your standards documents that must block, with the document it comes from].

Everything else is a suggestion: wording, naming, style, and a refactor you would prefer. A suggestion never blocks.

## Judge against the requirements

The requirements are [FILL: the issue the pull request closes, a spec file, or the description itself]. A choice the requirements leave open does not block.

## Do not report

- What the checks already catch, such as linter offenses and failing tests.
- A problem on a line the change did not touch, unless a production path reaches it. Say that it is outside the change; it does not block.

## Evidence

Each finding cites the file and line it rests on. A claim about behavior that you did not read in the code is not a finding.

<!--
REVIEW.md template. This file tells the reviewing agent what blocks a merge. The agent runs the
same review on its own work before each push, and CI runs it again on the pull request.
Replace each [FILL: ...] blank. Keep the list of blocking problems short and checkable: every item
should be something a reviewer can show with a file and line number.
REVIEW.md is a rule file: only the repo's owner merges changes to it.
-->

# Review instructions

## What blocks a merge

Only an Important finding blocks the merge. Report every place the change breaks a rule, each with its rule, not one example. A finding is Important when the change causes one of these:

- a bug the change introduces, such as a broken boundary case, or a migration that loses data;
- a wrong result: one that contradicts a line of the acceptance checklist or a requirement of the issue;
- a behavior change with no test, or with a test that passes without the change;
- [FILL: a risk specific to this repo, such as "a query on customer data that is not limited to the current account"];
- [FILL: a missing permission check, named the way this repo does it, such as "a controller action with no Pundit authorization"];
- a broken rule in [FILL: path to the standards document for code style].

Everything else is a Nit: wording, naming, style, and a refactor the reviewer merely prefers. A Nit never blocks.

## Always check

- [FILL: one thing the reviewer must look at in every change, such as "code that only runs in development stays behind its guard"]

## Judge against the requirements

The requirements are the issue the pull request closes, the acceptance checklist in the pull request description, and the description itself. A choice the requirements leave open is not Important.

## Do not report

- What the checks already catch: [FILL: the linters and scanners that run in CI, such as RuboCop and Brakeman], and failing tests.
- A problem on a line the change did not touch, unless a production path reaches it. Report that one as outside the change; it does not block.
- A decision recorded in the pull request description, unless the code no longer matches it.

## Proof

Each finding about behavior cites the file and line it rests on, not a guess from a name. Quote the line that could disprove the finding too.

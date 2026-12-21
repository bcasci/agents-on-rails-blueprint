# Rule: numbers that only improve

This rule has two parts. Both let a repo add a check today without first fixing every old problem, and both make sure the repo can only get better from there.

- **Recorded existing problems.** When a check is first turned on, the problems already in the code are written to a list. The check ignores the problems on the list, so only new problems fail.
- **Limits.** A number the checks measure, such as lines of test per line of code, has a limit written in a file. The measured number must stay within the limit.

Neither the list nor the limit may move in the wrong direction. The list may lose entries but not gain them. A limit may be tightened but not loosened. Only the owner may approve a move in the wrong direction.

## What the check receives

For recorded existing problems:

- `recorded_before`: the list on the main branch.
- `recorded_after`: the list in the change being checked.
- `found`: the problems the linter finds in the change.
- `approved_by_owner`: the entries the owner has approved adding. Most changes have none.

A problem is a file and a rule, such as `app/models/order.rb: NoValidateFalse`. Line numbers are left out, because lines move when code is edited above them.

For a limit:

- `name`: what is measured, and where the limit is: its entry in the `limits` section of `config/harness.yml`.
- `better`: `lower` when a smaller number is better, such as lines of test per line of code; `higher` when a larger number is better, such as test coverage.
- `limit_before`: the limit on the main branch.
- `limit_after`: the limit in the change being checked.
- `measured`: the number measured on the change.
- `approved_by_owner`: `true` when the owner has approved loosening the limit. Most changes leave it out. When the merge rules let only the owner merge a change to the file that holds the limits, the merge itself is the approval, so the check may always give `true` and only print a note.

## What it decides

For recorded existing problems, the check fails when:

1. A problem in `found` is not in `recorded_after`. The message names the file and the rule, and says to fix the problem.
2. `recorded_after` has an entry that `recorded_before` lacks, and the owner has not approved it. The message says to fix the problem instead of recording it.

An entry on the list whose problem is gone is not a failure. Removing it is a cleanup, and the weekly cleanup finds such entries.

For a limit, the check fails when:

1. The limit moved in the wrong direction (raised when lower is better, lowered when higher is better), and the owner has not approved it. The message gives both values and says only the owner may loosen a limit.
2. Otherwise, the measured number is on the wrong side of `limit_after`. A number equal to the limit passes. The message gives the measured number, the limit and the file, and says to improve the number, not to change the limit.

When the check passes after a change made the number better, the agent should tighten the limit to the new number in the same change. The check does not require it. The limits are in `config/harness.yml`, a rule file, so a change that tightens one also merges only by the owner.

## Messages

Each message says what is wrong and what to do instead. The exact words in [cases.yml](cases.yml) are examples; keep their content.

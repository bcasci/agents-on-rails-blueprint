# Rule: acceptance checklist before any edit

A hook runs before each tool that writes a file (Claude Code: PreToolUse, with the tools Write, Edit, MultiEdit and NotebookEdit). It refuses a file edit inside the repo while a change is in progress and its acceptance checklist has no line yet.

## What the check receives

- **change_in_progress**: whether a change is in progress on the current branch. Your repo decides how this is known. Boswell knows it from a state file in a folder per branch, which its build command creates when a change starts. The starter hook is simpler: every branch except `main` and `master` is a change.
- **checklist**: the text of the acceptance checklist of that change, or nothing when it has not been written.
- **tool**: the tool the agent is about to run, such as `Edit` or `Bash`.
- **path**: the file the tool would write, as the tool gave it.
- **inside_repo**: whether the path is inside the repo. A path is resolved against the folder the agent works in, then compared with the repo's top folder.
- **is_checklist_file**: whether the path is the file that holds the checklist itself.

## What it decides

Allow in each of these cases, checked in this order:

1. The agent is not working inside a git repo.
2. No change is in progress. The hook stays out of the way of other work.
3. The checklist has at least one line. A line is a checkbox, ticked or not: after an optional indent, `-` or `*`, a space, then `[ ]`, `[x]` or `[X]`. Other text does not count.
4. The path is the checklist file itself, so the agent can write the checklist.
5. The path is outside the repo, such as a scratch file in `/tmp`.

Otherwise, refuse.

The hook sees only the tools that write files. It does not refuse a shell command, even one that writes a file. Later checks read the checklist again before the push and on the pull request, so this gap does not let unfinished work merge.

The hook does not judge whether the lines are good. That is the reviewing agent's job.

## The message

When it refuses, the hook says what to do instead:

```text
Write the acceptance checklist first: one line per result this change must deliver, as "- [ ] <result>", in <path of the checklist file>. Then edit the code.
Example line: - [ ] The customers page shows "No orders yet" for a customer with no order
```

Boswell's own message names the command that writes its list, because Boswell writes the list with a command instead of a file edit.

## When the hook cannot decide

When the hook crashes or cannot read its input, it refuses, and says so. The `|| exit 2` in [settings.json](settings.json) covers a crash the script cannot catch itself.

## Proving it

Start from [the starter hook](pre-edit-acceptance-checklist.rb), or build the hook in your repo's language. For each case in [cases.yml](cases.yml), give the hook the input and confirm the decision and, for a refusal, the message.

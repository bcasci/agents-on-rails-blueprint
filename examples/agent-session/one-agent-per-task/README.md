# One agent per task: examples

The examples for [One agent per task](../../../docs/04-the-agents-work.md#one-agent-per-task).

| File | What it is |
| --- | --- |
| [coder.md](coder.md) | A starter agent definition. Save it as `.claude/agents/coder.md`, the folder where Claude Code looks for a repo's agents. It says what the agent does, which tools it has, and what it returns. |
| [task-prompt.template.md](task-prompt.template.md) | What the main agent writes in the prompt of each task, with blanks to fill. |
| [boswell-coder.md](boswell-coder.md) | Part of Boswell's definition of the same kind of agent. |

The name, the description, the tools and the folder follow [Claude Code's documentation on subagents](https://code.claude.com/docs/en/sub-agents), its word for an agent that another agent starts. For other coding tools this is to be explored.

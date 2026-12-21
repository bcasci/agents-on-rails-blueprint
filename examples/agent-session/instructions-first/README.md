# Instructions the agent reads first

Examples for the concept explained in [chapter 03](../../../docs/03-instructions.md#instructions-the-agent-reads-first).

| File | What it is |
| --- | --- |
| [AGENTS.template.md](AGENTS.template.md) | A root AGENTS.md with blanks to fill: the stack, the commands, the rules for every change, and the pointer to the standards index. |
| [standard.template.md](standard.template.md) | A standards document with blanks to fill, with the one-line description that the index lists. |
| [harness.template.md](harness.template.md) | A standards document about the harness itself: which of its parts to test and how, and when to add a check. It has one blank to fill. |
| [area-AGENTS.template.md](area-AGENTS.template.md) | An AGENTS.md for one folder, such as `app/models/`, with blanks to fill: a short checklist that points to the standards document. |
| [SKILL.template.md](SKILL.template.md) | A skill (saved instructions for a repeated task) with blanks to fill: its name, when to use it, its steps and how to tell it worked. |
| [boswell-standards-index.md](boswell-standards-index.md) | Part of Boswell's standards index: one line per document, saying when to read it. |
| [boswell-area-AGENTS.md](boswell-area-AGENTS.md) | Boswell's AGENTS.md for the models folder: a short checklist that points to the standards document. |

If you write `AGENTS.md`, make a `CLAUDE.md` beside it that is a link to it (`ln -s AGENTS.md CLAUDE.md`), so every coding tool reads the same file. Do this in each sub-folder too. By default, Claude Code reads no `AGENTS.md` when it finds a `CLAUDE.md` in the folder it was started in or above it, so a sub-folder's `AGENTS.md` alone would be missed. On Windows, where a link may not work, write a `CLAUDE.md` with the one line `@AGENTS.md` instead.

Claude Code looks for a repo's skills in `.claude/skills/<name>/SKILL.md`. Both statements come from Claude Code's documentation, on [instruction files](https://code.claude.com/docs/en/memory) and [skills](https://code.claude.com/docs/en/skills). For other coding tools, where skills go is to be explored.

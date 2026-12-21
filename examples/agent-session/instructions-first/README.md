# Instructions the agent reads first

Examples for the concept explained in [chapter 03](../../../docs/03-instructions.md#instructions-the-agent-reads-first).

| File | What it is |
| --- | --- |
| [AGENTS.template.md](AGENTS.template.md) | A root AGENTS.md with blanks to fill: the stack, the commands, the rules for every change, and the pointer to the standards index. |
| [standard.template.md](standard.template.md) | A standards document with blanks to fill, with the one-line description that the index lists. |
| [boswell-standards-index.md](boswell-standards-index.md) | Part of Boswell's standards index: one line per document, saying when to read it. |
| [boswell-area-AGENTS.md](boswell-area-AGENTS.md) | Boswell's AGENTS.md for the models folder: a short checklist that points to the standards document. |

Claude Code reads `CLAUDE.md`. If you write `AGENTS.md`, make `CLAUDE.md` a link to it (`ln -s AGENTS.md CLAUDE.md`), so every coding tool reads the same file.

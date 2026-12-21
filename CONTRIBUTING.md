# Contributing

Thank you for helping. This blueprint comes from one person's work on one Rails app. It gets better when people who run other repos and other coding tools add what they know.

## What helps most

- **Mappings for other coding tools.** The table in [docs/02-the-grid.md](docs/02-the-grid.md) names each moment and the Claude Code event that matches it. The Codex, Cursor and Gemini CLI columns read "To be explored". If you know the matching event in one of those tools, or in another tool, open a pull request with the event name and a link to that tool's documentation.
- **Fixes.** A sentence that is unclear, a wrong fact, a broken link.
- **Examples from other repos.** If you set up one of the concepts in your own Rails repo, a short excerpt with a sentence on what it does is welcome. Remove private details first.

## How to make a change

1. Read [docs/CONVENTIONS.md](docs/CONVENTIONS.md). It lists the file paths, IDs, terms and heading layout that every chapter follows. If you are an AI agent, read [docs/agents/maintain-this-repo.md](docs/agents/maintain-this-repo.md) first.
2. Make your change in a branch and open a pull request.
3. Run the self-check on your machine before you push: `ruby bin/check-blueprint`. It needs only Ruby, with no gems. CI runs the same script on every pull request, and the pull request merges only when it passes.

If your change adds or removes something the blueprint gives its readers, say so in the pull request. [deliverables.yml](deliverables.yml) lists those things, and only the owner merges a change to that list. The self-check fails when a file on it is missing.

## Writing style

- Write plain, full sentences that say who does what and when.
- Define a term the first time you use it, and add it to [docs/terms.md](docs/terms.md).
- Keep excerpts short. Remove names of customers, products and people, and issue numbers.

## License

By contributing, you agree that your contribution is shared under the [MIT license](LICENSE).

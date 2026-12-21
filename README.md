# Agents on Rails: a blueprint

This repo describes one way to set up a Rails application so that AI coding agents can do most of the development work safely. It describes the overall design. It is not a tool to install.

The main idea is simple. At many moments during a change (when the agent starts, before it edits a file, when it commits, when it pushes, and when a pull request is reviewed), automated checks run. These checks guide the agent, stop it when something is wrong, and decide when the work is finished. The agent does not decide on its own that it is done.

I wrote about the background and the reasons in a blog post: [How I configure a Rails app to be managed by AI](https://www.brandoncasci.com/2026/12/16/how-i-configure-a-rails-app-to-be-managed-by-ai.html).

## Where this comes from

The blueprint is extracted from my work on Boswell, a Rails app that AI agents build and maintain. Boswell is the example throughout. The tools it uses are examples, not requirements.

This is not a complete solution, and it will not fit every repo as written. Each team will need to do the last part of the work in its own repo. Contributions are welcome: event mappings for other coding tools, fixes, and examples from other repos. See [CONTRIBUTING.md](CONTRIBUTING.md). I am open to working with others to formalize it further.

## The design at a glance

![The grid: four places where checks run, the eight steps of one change, and a weekly job](docs/grid.svg)

The diagram is a grid. Each column is a place where checks can run: the agent's own work, the agent's hooks, git hooks, and CI with the pull request. Each row is a moment in the life of one change, from receiving the task (row 1) to merging it (row 8), with a weekly job at the bottom. Each box says what happens there, gives an example tool in grey, and has a dashed box where you can add your own check.

When the agent tries to finish (the "Tries to finish" box), a hook reads the state of git, the pull request and both statuses. If anything is unfinished, the hook sends the agent back to work.

[grid.yml](grid.yml) holds the same grid as data, so that an agent can read it.

## A few terms

The full list is in [docs/terms.md](docs/terms.md). These five come up on every page.

- An **agent** is an AI model working inside a coding tool, such as Claude Code, that reads, edits and runs code in a repo.
- A **hook** is a small script that a tool runs automatically at a set moment. Agent hooks run inside the coding tool. Git hooks run when git commits or pushes.
- A **check** is any automated test of the work, such as a hook, a linter, a test suite or a review. A check either passes or stops the work.
- The **acceptance checklist** is the list of results a change must deliver, one per line. The agent writes it before editing any code, and ticks each line with proof when the result is delivered.
- **CI** (continuous integration) is the service that runs the checks on every push to a pull request, for example GitHub Actions. It posts a pass or fail **status** on the pull request.

## How to read this repo

If you are a person, read the chapters in order. Each one is short.

1. [Principles](docs/01-principles.md): the five ideas behind the design, and the mistakes that led to them.
2. [The grid](docs/02-the-grid.md): how to read the diagram, the plain name of each moment, and the concepts placed on it.
3. [Instructions the agent reads first](docs/03-instructions.md): the short instruction file every agent reads when its session starts, and the standards documents it points to.
4. [The agent's work and the acceptance checklist](docs/04-the-agents-work.md): the acceptance checklist the agent writes before any edit, and how it tests its own work before pushing.
5. [Agent hooks](docs/05-agent-hooks.md): the hooks that refuse unsafe commands, require generators for chosen new files, and keep the agent working until the pull request is finished.
6. [Git hooks](docs/06-git-hooks.md): the checks that run when the agent commits and pushes, and numbers that only improve.
7. [CI and the pull request](docs/07-ci-and-pull-request.md): one command for every check, the review by a second agent, and the rules for merging.
8. [The weekly cleanup](docs/08-weekly.md): the scheduled job that finds slow decay across the repo, and how the rules stay current.
9. [One change from start to merge](docs/09-one-change.md): one change followed through every column, with each refusal the agent meets and what it does next.
10. [Getting started](docs/10-getting-started.md): which parts to build first, what the owner does, and how to tell the design is working.

Each concept chapter uses the same three headings, so you can see what to keep and what to change:

- **Keep as is**: the idea, which is the same in every repo.
- **Set for your repo**: the values you choose.
- **Add your own**: where your own checks and tools fit at the same moment.

If you are an AI agent asked to apply this blueprint to a Rails repo, start with [AGENTS.md](AGENTS.md).

## What is in the repo

| Path | What it holds |
| --- | --- |
| [README.md](README.md) | This page, for people |
| [AGENTS.md](AGENTS.md) | For AI agents: how to apply the blueprint to a Rails repo |
| [grid.yml](grid.yml) | The grid as data, one entry per box, with stable IDs |
| [docs/](docs/) | The chapters, the terms list and the diagram |
| [examples/](examples/) | Excerpts, templates, configuration snippets, and rules with example inputs, grouped by column |
| [CONTRIBUTING.md](CONTRIBUTING.md) | How to help |
| [bin/check-blueprint](bin/check-blueprint) | The repo's self-check, which keeps the documents consistent; CI runs it on every pull request |

## License

MIT. See [LICENSE](LICENSE). The short excerpts from Boswell are shared under the same license, with private details removed.
